"""Line-oriented compile-time preprocessor for .sk files (%for/%if/%let/%macro + {{expr}}).

Zero external dependencies (Python stdlib AST evaluator). Preserves exact origin
(path, line, expansion context) on every emitted line so lexer/parser/type/isel
errors report the original template line and active template bindings.

Usage (dump expanded .sk):
    python3 dev/opt/pp.py [-D STR_TEST] [--unit evex] [--lines] strlen.sk
"""
import sys
from pathlib import Path

if __name__ == '__main__' and not __package__:
    _here = Path(__file__).resolve().parent
    sys.path[:] = [p for p in sys.path if Path(p or '.').resolve() != _here]
    sys.path.insert(0, str(_here.parent))

import argparse
import ast
import operator
import re
from dataclasses import dataclass

if __package__:
    from .source import Error, Token
else:
    from opt.source import Error, Token


@dataclass(frozen=True)
class SourceLine:
    text: str
    path: str
    line: int
    context: str = ''


@dataclass(frozen=True)
class IsaInfo:
    name: str
    rank: int
    vec: str
    BYTES: int
    BITS: int
    EVEX: bool
    VEX: bool
    BMI: bool
    MASK: str
    MASK_ALL: int
    PACK2_BYTES: int
    PACK4_BYTES: int
    SHIFT: int

    def __str__(self):
        return self.name

    def _cmp_key(self, other):
        if isinstance(other, IsaInfo):
            return other.rank
        if isinstance(other, str) and other in ISAS:
            return ISAS[other].rank
        return NotImplemented

    def __lt__(self, other):
        k = self._cmp_key(other)
        return NotImplemented if k is NotImplemented else self.rank < k

    def __le__(self, other):
        k = self._cmp_key(other)
        return NotImplemented if k is NotImplemented else self.rank <= k

    def __gt__(self, other):
        k = self._cmp_key(other)
        return NotImplemented if k is NotImplemented else self.rank > k

    def __ge__(self, other):
        k = self._cmp_key(other)
        return NotImplemented if k is NotImplemented else self.rank >= k

    def with_width(self, width):
        if width not in (16, 32, 64):
            raise ValueError('ISA width must be 16, 32, or 64, got %r' % (width,))
        bits = width * 8
        shift = {16: 4, 32: 5, 64: 6}[width]
        return IsaInfo(
            name=self.name,
            rank=self.rank,
            vec='v%d' % width,
            BYTES=width,
            BITS=bits,
            EVEX=self.EVEX or width == 64,
            VEX=self.VEX,
            BMI=self.BMI,
            MASK='m%d' % width,
            MASK_ALL=(1 << width) - 1,
            PACK2_BYTES=width * 2,
            PACK4_BYTES=width * 4,
            SHIFT=shift,
        )


def _make_isa(name, rank, width, evex, vex, bmi):
    shift = {16: 4, 32: 5, 64: 6}[width]
    return IsaInfo(
        name=name,
        rank=rank,
        vec='v%d' % width,
        BYTES=width,
        BITS=width * 8,
        EVEX=evex,
        VEX=vex,
        BMI=bmi,
        MASK='m%d' % width,
        MASK_ALL=(1 << width) - 1,
        PACK2_BYTES=width * 2,
        PACK4_BYTES=width * 4,
        SHIFT=shift,
    )


ISAS = {
    'sse2': _make_isa('sse2', 0, 16, False, False, False),
    'sse42': _make_isa('sse42', 1, 16, False, False, False),
    'avx2': _make_isa('avx2', 2, 32, False, True, True),
    'evex': _make_isa('evex', 3, 32, True, True, True),
    'evex512': _make_isa('evex512', 4, 64, True, True, True),
}


@dataclass(frozen=True)
class _Macro:
    name: str
    params: tuple
    defaults: tuple
    body: list
    path: str
    line: int


_BINOPS = {
    ast.Add: operator.add,
    ast.Sub: operator.sub,
    ast.Mult: operator.mul,
    ast.Div: operator.truediv,
    ast.FloorDiv: operator.floordiv,
    ast.Mod: operator.mod,
    ast.Pow: operator.pow,
    ast.LShift: operator.lshift,
    ast.RShift: operator.rshift,
    ast.BitOr: operator.or_,
    ast.BitXor: operator.xor,
    ast.BitAnd: operator.and_,
}

_UNARYOPS = {
    ast.UAdd: operator.pos,
    ast.USub: operator.neg,
    ast.Not: operator.not_,
    ast.Invert: operator.invert,
}

_CMPOPS = {
    ast.Eq: operator.eq,
    ast.NotEq: operator.ne,
    ast.Lt: operator.lt,
    ast.LtE: operator.le,
    ast.Gt: operator.gt,
    ast.GtE: operator.ge,
    ast.In: lambda a, b: a in b,
    ast.NotIn: lambda a, b: a not in b,
    ast.Is: operator.is_,
    ast.IsNot: operator.is_not,
}

_SAFE_STR_METHODS = frozenset({
    'upper', 'lower', 'startswith', 'endswith', 'replace', 'split', 'rsplit',
    'strip', 'lstrip', 'rstrip', 'join', 'removeprefix', 'removesuffix',
})
_SAFE_DICT_METHODS = frozenset({'get', 'keys', 'values', 'items'})
_SAFE_ISA_METHODS = frozenset({'with_width'})

_BUILTINS = {
    'true': True,
    'false': False,
    'range': range,
    'len': len,
    'enumerate': enumerate,
    'zip': zip,
    'min': min,
    'max': max,
    'abs': abs,
    'int': int,
    'str': str,
    'hex': hex,
    'bool': bool,
    'tuple': tuple,
    'list': list,
    'sorted': sorted,
    'reversed': reversed,
    'sum': sum,
    'any': any,
    'all': all,
}


def _pp_err(path, line, col, msg, ctx=''):
    Token('pp', '', str(path), line, col, ctx).error(msg)


def _format_val(val):
    if isinstance(val, bool):
        return 'true' if val else 'false'
    if isinstance(val, IsaInfo):
        return val.name
    if val is None:
        return ''
    return str(val)


def _short_val(val):
    if isinstance(val, IsaInfo):
        return val.name
    s = repr(val) if isinstance(val, str) else str(val)
    return s if len(s) <= 24 else s[:21] + '...'


def _bracket_balance(text):
    depth = 0
    quote = None
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if quote:
            if ch == '\\' and i + 1 < n:
                i += 2
                continue
            if ch == quote:
                quote = None
            i += 1
            continue
        if ch == '#':
            break
        if ch in ('"', "'"):
            quote = ch
        elif ch in '([{':
            depth += 1
        elif ch in ')]}':
            depth -= 1
        i += 1
    return depth


def _assign_target(target, value, env, path, line, ctx):
    if isinstance(target, ast.Name):
        env[target.id] = value
        return [(target.id, value)]
    if isinstance(target, (ast.Tuple, ast.List)):
        try:
            items = list(value)
        except TypeError:
            _pp_err(path, line, 1, 'cannot unpack non-iterable %s' % type(value).__name__, ctx)
        if len(items) != len(target.elts):
            _pp_err(path, line, 1, 'unpack mismatch: expected %d values, got %d' % (len(target.elts), len(items)), ctx)
        bound = []
        for sub, item in zip(target.elts, items):
            bound.extend(_assign_target(sub, item, env, path, line, ctx))
        return bound
    _pp_err(path, line, 1, 'unsupported assignment target in preprocessor', ctx)


class _Evaluator:
    def __init__(self, runner, path, line, ctx):
        self.runner = runner
        self.path = path
        self.line = line
        self.ctx = ctx

    def eval_expr(self, text, env):
        try:
            tree = ast.parse(text.strip(), mode='eval')
        except SyntaxError as e:
            _pp_err(self.path, self.line, e.offset or 1, 'preprocessor expression syntax error: %s' % e.msg, self.ctx)
        return self._eval(tree.body, env)

    def _eval(self, node, env):
        if isinstance(node, ast.Constant):
            return node.value
        if isinstance(node, ast.Name):
            if node.id in env:
                return env[node.id]
            _pp_err(self.path, self.line, 1, 'undefined preprocessor name %r' % node.id, self.ctx)
        if isinstance(node, ast.Tuple):
            return tuple(self._eval(e, env) for e in node.elts)
        if isinstance(node, ast.List):
            return [self._eval(e, env) for e in node.elts]
        if isinstance(node, ast.Set):
            return {self._eval(e, env) for e in node.elts}
        if isinstance(node, ast.Dict):
            return {self._eval(k, env): self._eval(v, env) for k, v in zip(node.keys, node.values)}
        if isinstance(node, ast.UnaryOp):
            fn = _UNARYOPS.get(type(node.op))
            if fn is None:
                _pp_err(self.path, self.line, 1, 'unsupported unary op', self.ctx)
            return fn(self._eval(node.operand, env))
        if isinstance(node, ast.BinOp):
            fn = _BINOPS.get(type(node.op))
            if fn is None:
                _pp_err(self.path, self.line, 1, 'unsupported binary op', self.ctx)
            try:
                return fn(self._eval(node.left, env), self._eval(node.right, env))
            except Exception as e:
                _pp_err(self.path, self.line, 1, 'preprocessor eval error: %s' % e, self.ctx)
        if isinstance(node, ast.BoolOp):
            if isinstance(node.op, ast.And):
                val = True
                for v in node.values:
                    val = self._eval(v, env)
                    if not val:
                        return val
                return val
            val = False
            for v in node.values:
                val = self._eval(v, env)
                if val:
                    return val
            return val
        if isinstance(node, ast.Compare):
            left = self._eval(node.left, env)
            for op, comp in zip(node.ops, node.comparators):
                right = self._eval(comp, env)
                fn = _CMPOPS.get(type(op))
                if fn is None:
                    _pp_err(self.path, self.line, 1, 'unsupported comparison op', self.ctx)
                if not fn(left, right):
                    return False
                left = right
            return True
        if isinstance(node, ast.IfExp):
            return self._eval(node.body, env) if self._eval(node.test, env) else self._eval(node.orelse, env)
        if isinstance(node, ast.Attribute):
            if node.attr.startswith('_'):
                _pp_err(self.path, self.line, 1, 'private attribute %r not allowed in preprocessor' % node.attr, self.ctx)
            obj = self._eval(node.value, env)
            if isinstance(obj, dict) and node.attr in obj:
                return obj[node.attr]
            if isinstance(obj, str) and node.attr in _SAFE_STR_METHODS:
                return getattr(obj, node.attr)
            if isinstance(obj, dict) and node.attr in _SAFE_DICT_METHODS:
                return getattr(obj, node.attr)
            if isinstance(obj, IsaInfo):
                if hasattr(obj, node.attr):
                    return getattr(obj, node.attr)
            _pp_err(self.path, self.line, 1, 'object %r has no attribute %r' % (obj, node.attr), self.ctx)
        if isinstance(node, ast.Subscript):
            obj = self._eval(node.value, env)
            if isinstance(node.slice, ast.Slice):
                lo = self._eval(node.slice.lower, env) if node.slice.lower is not None else None
                hi = self._eval(node.slice.upper, env) if node.slice.upper is not None else None
                st = self._eval(node.slice.step, env) if node.slice.step is not None else None
                key = slice(lo, hi, st)
            else:
                key = self._eval(node.slice, env)
            try:
                return obj[key]
            except Exception as e:
                _pp_err(self.path, self.line, 1, 'preprocessor subscript error: %s' % e, self.ctx)
        if isinstance(node, ast.JoinedStr):
            parts = []
            for v in node.values:
                if isinstance(v, ast.FormattedValue):
                    val = self._eval(v.value, env)
                    if v.format_spec is not None:
                        spec = self._eval(v.format_spec, env)
                        parts.append(format(val, spec))
                    else:
                        parts.append(_format_val(val))
                else:
                    parts.append(str(self._eval(v, env)))
            return ''.join(parts)
        if isinstance(node, (ast.ListComp, ast.GeneratorExp, ast.SetComp)):
            out = []
            self._eval_comp(node.generators, 0, env, lambda e: out.append(self._eval(node.elt, e)))
            if isinstance(node, ast.SetComp):
                return set(out)
            return out
        if isinstance(node, ast.DictComp):
            out = {}
            self._eval_comp(node.generators, 0, env, lambda e: out.__setitem__(self._eval(node.key, e), self._eval(node.value, e)))
            return out
        if isinstance(node, ast.Call):
            fn = self._eval(node.func, env)
            args = [self._eval(a, env) for a in node.args]
            kwargs = {kw.arg: self._eval(kw.value, env) for kw in node.keywords}
            if isinstance(fn, _Macro):
                lines = self.runner.invoke_macro(fn, args, kwargs, env, '', self.path, self.line, self.ctx)
                return '\n'.join(sl.text.strip() for sl in lines if sl.text.strip())
            if callable(fn):
                try:
                    return fn(*args, **kwargs)
                except Exception as e:
                    _pp_err(self.path, self.line, 1, 'preprocessor call error: %s' % e, self.ctx)
            _pp_err(self.path, self.line, 1, 'object %r is not callable in preprocessor' % (fn,), self.ctx)
        _pp_err(self.path, self.line, 1, 'unsupported expression %s in preprocessor' % type(node).__name__, self.ctx)

    def _eval_comp(self, gens, idx, env, emit):
        if idx == len(gens):
            emit(env)
            return
        g = gens[idx]
        for item in self._eval(g.iter, env):
            sub = dict(env)
            _assign_target(g.target, item, sub, self.path, self.line, self.ctx)
            if all(self._eval(cond, sub) for cond in g.ifs):
                self._eval_comp(gens, idx + 1, sub, emit)


# AST nodes for structured preprocessor blocks.
@dataclass
class _TextNode:
    text: str
    line: int


@dataclass
class _LetNode:
    target: ast.AST
    expr: ast.AST
    line: int


@dataclass
class _ForNode:
    target: ast.AST
    iter_expr: ast.AST
    body: list
    line: int


@dataclass
class _IfNode:
    branches: list  # [(cond_ast_or_None, body_nodes, line), ...]
    line: int


@dataclass
class _MacroDefNode:
    name: str
    params: tuple
    default_exprs: tuple
    body: list
    line: int


@dataclass
class _CallNode:
    indent: str
    call_ast: ast.Call
    line: int


_DIRECTIVE_RE = re.compile(r'^([ \t]*)%([A-Za-z_][A-Za-z_0-9]*|%|//)?(.*)$')


def _parse_lines(raw_lines, path):
    """Parse raw source lines into a structured preprocessor AST."""
    items = []  # [(kind, indent, rest, line_no)]
    i = 0
    n = len(raw_lines)
    while i < n:
        line = raw_lines[i]
        line_no = i + 1
        m = _DIRECTIVE_RE.match(line)
        if not m:
            items.append(('text', '', line, line_no))
            i += 1
            continue
        indent, kw, rest = m.group(1), m.group(2), m.group(3)
        if kw in ('%', '//') or (kw is None and rest.strip() == ''):
            i += 1
            continue
        if kw is None:
            _pp_err(path, line_no, len(indent) + 1, 'invalid preprocessor directive %r' % line.strip())
        # Support multi-line directives when parentheses/brackets/braces stay open.
        joined = rest
        depth = _bracket_balance(joined)
        while depth > 0:
            i += 1
            if i >= n:
                _pp_err(path, line_no, len(indent) + 1, 'unclosed bracket in %%%s directive' % kw)
            joined += '\n' + raw_lines[i]
            depth = _bracket_balance(joined)
        if depth < 0:
            _pp_err(path, line_no, len(indent) + 1, 'unexpected closing bracket in %%%s directive' % kw)
        items.append((kw, indent, joined.strip(), line_no))
        i += 1

    def parse_block(idx, stop_kws, open_kind=None, open_line=0):
        nodes = []
        while idx < len(items):
            kind, indent, rest, line_no = items[idx]
            if kind == 'text':
                nodes.append(_TextNode(rest, line_no))
                idx += 1
                continue
            if kind in stop_kws:
                return nodes, idx, kind, rest, line_no
            if kind in ('end', 'endfor', 'endif', 'endmacro', 'elif', 'else'):
                _pp_err(path, line_no, 1, 'unexpected %%%s without matching block' % kind)
            if kind == 'let':
                try:
                    mod = ast.parse(rest, mode='exec')
                except SyntaxError as e:
                    _pp_err(path, line_no, 1, 'invalid %%let syntax: %s' % e.msg)
                if len(mod.body) != 1 or not isinstance(mod.body[0], ast.Assign) or len(mod.body[0].targets) != 1:
                    _pp_err(path, line_no, 1, '%%let expects <target> = <expr>')
                nodes.append(_LetNode(mod.body[0].targets[0], mod.body[0].value, line_no))
                idx += 1
                continue
            if kind == 'for':
                hdr = rest[:-1].rstrip() if rest.endswith(':') else rest
                try:
                    mod = ast.parse('for %s:\n    pass' % hdr, mode='exec')
                except SyntaxError as e:
                    _pp_err(path, line_no, 1, 'invalid %%for syntax: %s' % e.msg)
                if len(mod.body) != 1 or not isinstance(mod.body[0], ast.For):
                    _pp_err(path, line_no, 1, '%%for expects <target> in <expr>')
                fnode = mod.body[0]
                body, idx, end_kw, end_rest, end_line = parse_block(idx + 1, ('end', 'endfor'), 'for', line_no)
                if end_rest:
                    _pp_err(path, end_line, 1, 'unexpected trailing text after %%%s' % end_kw)
                nodes.append(_ForNode(fnode.target, fnode.iter, body, line_no))
                idx += 1
                continue
            if kind == 'if':
                branches = []
                cur_cond_str = rest[:-1].rstrip() if rest.endswith(':') else rest
                cur_line = line_no
                idx += 1
                while True:
                    if cur_cond_str is not None:
                        try:
                            cond_ast = ast.parse(cur_cond_str, mode='eval').body
                        except SyntaxError as e:
                            _pp_err(path, cur_line, 1, 'invalid %%if/%%elif condition: %s' % e.msg)
                    else:
                        cond_ast = None
                    stop = ('end', 'endif') if cur_cond_str is None else ('elif', 'else', 'end', 'endif')
                    body, idx, next_kw, next_rest, next_line = parse_block(idx, stop, 'if', line_no)
                    branches.append((cond_ast, body, cur_line))
                    if next_kw in ('end', 'endif'):
                        if next_rest:
                            _pp_err(path, next_line, 1, 'unexpected trailing text after %%%s' % next_kw)
                        idx += 1
                        break
                    if next_kw == 'elif':
                        cur_cond_str = next_rest[:-1].rstrip() if next_rest.endswith(':') else next_rest
                        cur_line = next_line
                        idx += 1
                    else:
                        if next_rest not in ('', ':'):
                            _pp_err(path, next_line, 1, 'unexpected trailing text after %%else')
                        cur_cond_str = None
                        cur_line = next_line
                        idx += 1
                nodes.append(_IfNode(branches, line_no))
                continue
            if kind == 'macro':
                hdr = rest[:-1].rstrip() if rest.endswith(':') else rest
                try:
                    mod = ast.parse('def %s:\n    pass' % hdr, mode='exec')
                except SyntaxError as e:
                    _pp_err(path, line_no, 1, 'invalid %%macro syntax: %s' % e.msg)
                if len(mod.body) != 1 or not isinstance(mod.body[0], ast.FunctionDef):
                    _pp_err(path, line_no, 1, '%%macro expects name(param1, ...)')
                fn = mod.body[0]
                if fn.args.vararg or fn.args.kwarg or fn.args.kwonlyargs or fn.args.posonlyargs:
                    _pp_err(path, line_no, 1, '%%macro supports only simple positional parameters')
                params = tuple(a.arg for a in fn.args.args)
                default_exprs = tuple(fn.args.defaults)
                body, idx, end_kw, end_rest, end_line = parse_block(idx + 1, ('end', 'endmacro'), 'macro', line_no)
                if end_rest:
                    _pp_err(path, end_line, 1, 'unexpected trailing text after %%%s' % end_kw)
                nodes.append(_MacroDefNode(fn.name, params, default_exprs, body, line_no))
                idx += 1
                continue
            if kind == 'call':
                try:
                    expr = ast.parse(rest, mode='eval').body
                except SyntaxError as e:
                    _pp_err(path, line_no, 1, 'invalid %%call syntax: %s' % e.msg)
                if not isinstance(expr, ast.Call):
                    _pp_err(path, line_no, 1, '%%call expects macro_name(args...)')
                nodes.append(_CallNode(indent, expr, line_no))
                idx += 1
                continue
            _pp_err(path, line_no, 1, 'unknown preprocessor directive %%%s' % kind)
        if open_kind is not None:
            _pp_err(path, open_line, 1, 'unclosed %%%s directive (missing %%end)' % open_kind)
        return nodes, idx, None, '', 0

    nodes, _, _, _, _ = parse_block(0, ())
    return nodes


def _interpolate_line(text, evaluator, env, path, line, ctx):
    """Expand {{ expr }} interpolations in a single non-directive line."""
    if '{{' not in text:
        return text
    out = []
    i = 0
    n = len(text)
    while i < n:
        if text[i] == '\\' and i + 2 < n and text[i + 1:i + 3] == '{{':
            out.append('{{')
            i += 3
            continue
        if text[i:i + 2] != '{{':
            out.append(text[i])
            i += 1
            continue
        start = i
        i += 2
        depth = 0
        quote = None
        found = False
        while i < n:
            ch = text[i]
            if quote:
                if ch == '\\' and i + 1 < n:
                    i += 2
                    continue
                if ch == quote:
                    quote = None
                i += 1
                continue
            if ch in ('"', "'"):
                quote = ch
                i += 1
                continue
            if ch == '{':
                depth += 1
                i += 1
                continue
            if ch == '}':
                if depth == 0 and i + 1 < n and text[i + 1] == '}':
                    expr_text = text[start + 2:i]
                    val = evaluator.eval_expr(expr_text, env)
                    out.append(_format_val(val))
                    i += 2
                    found = True
                    break
                depth -= 1
                i += 1
                continue
            i += 1
        if not found:
            _pp_err(path, line, start + 1, 'unclosed {{ ... }} interpolation', ctx)
    return ''.join(out)


class _Runner:
    def __init__(self, path):
        self.path = str(path)

    def _dedent_prefix(self, lines):
        indents = [len(sl.text) - len(sl.text.lstrip(' \t')) for sl in lines if sl.text.strip()]
        return min(indents) if indents else 0

    def invoke_macro(self, macro, args, kwargs, caller_env, indent, call_path, call_line, ctx):
        n_params = len(macro.params)
        n_req = n_params - len(macro.defaults)
        if len(args) > n_params:
            _pp_err(call_path, call_line, 1, 'macro %s expects at most %d args, got %d' % (macro.name, n_params, len(args)), ctx)
        sub_env = dict(caller_env)
        bound_parts = []
        for idx, pname in enumerate(macro.params):
            if idx < len(args):
                if pname in kwargs:
                    _pp_err(call_path, call_line, 1, 'macro %s got duplicate arg %r' % (macro.name, pname), ctx)
                val = args[idx]
            elif pname in kwargs:
                val = kwargs.pop(pname)
            elif idx >= n_req:
                val = macro.defaults[idx - n_req]
            else:
                _pp_err(call_path, call_line, 1, 'macro %s missing required arg %r' % (macro.name, pname), ctx)
            sub_env[pname] = val
            bound_parts.append('%s=%s' % (pname, _short_val(val)))
        if kwargs:
            _pp_err(call_path, call_line, 1, 'macro %s got unexpected keyword arg %r' % (macro.name, next(iter(kwargs))), ctx)
        sub_ctx = '%s(%s)' % (macro.name, ', '.join(bound_parts))
        full_ctx = '%s, %s' % (ctx, sub_ctx) if ctx else sub_ctx
        out = []
        self.exec_nodes(macro.body, sub_env, full_ctx, out)
        strip = self._dedent_prefix(out)
        if strip or indent:
            out = [
                SourceLine((indent + sl.text[strip:]) if sl.text.strip() else '', sl.path, sl.line, sl.context)
                for sl in out
            ]
        return out

    def exec_nodes(self, nodes, env, ctx, out):
        for node in nodes:
            if isinstance(node, _TextNode):
                ev = _Evaluator(self, self.path, node.line, ctx)
                expanded = _interpolate_line(node.text, ev, env, self.path, node.line, ctx)
                if '\n' in expanded:
                    for part in expanded.split('\n'):
                        out.append(SourceLine(part, self.path, node.line, ctx))
                else:
                    out.append(SourceLine(expanded, self.path, node.line, ctx))
            elif isinstance(node, _LetNode):
                ev = _Evaluator(self, self.path, node.line, ctx)
                val = ev._eval(node.expr, env)
                _assign_target(node.target, val, env, self.path, node.line, ctx)
            elif isinstance(node, _ForNode):
                ev = _Evaluator(self, self.path, node.line, ctx)
                iterable = ev._eval(node.iter_expr, env)
                try:
                    items = list(iterable)
                except TypeError:
                    _pp_err(self.path, node.line, 1, '%%for expression is not iterable (%s)' % type(iterable).__name__, ctx)
                for item in items:
                    sub_env = dict(env)
                    bound = _assign_target(node.target, item, sub_env, self.path, node.line, ctx)
                    step_ctx = ', '.join('%s=%s' % (k, _short_val(v)) for k, v in bound)
                    full_ctx = '%s, %s' % (ctx, step_ctx) if ctx else step_ctx
                    self.exec_nodes(node.body, sub_env, full_ctx, out)
            elif isinstance(node, _IfNode):
                for cond_ast, body, bline in node.branches:
                    if cond_ast is None:
                        self.exec_nodes(body, env, ctx, out)
                        break
                    ev = _Evaluator(self, self.path, bline, ctx)
                    if ev._eval(cond_ast, env):
                        self.exec_nodes(body, env, ctx, out)
                        break
            elif isinstance(node, _MacroDefNode):
                ev = _Evaluator(self, self.path, node.line, ctx)
                defaults = tuple(ev._eval(d, env) for d in node.default_exprs)
                env[node.name] = _Macro(node.name, node.params, defaults, node.body, self.path, node.line)
            elif isinstance(node, _CallNode):
                ev = _Evaluator(self, self.path, node.line, ctx)
                fn = ev._eval(node.call_ast.func, env)
                if not isinstance(fn, _Macro):
                    _pp_err(self.path, node.line, 1, '%%call target %r is not a macro' % (fn,), ctx)
                args = [ev._eval(a, env) for a in node.call_ast.args]
                kwargs = {kw.arg: ev._eval(kw.value, env) for kw in node.call_ast.keywords}
                out.extend(self.invoke_macro(fn, args, kwargs, env, node.indent, self.path, node.line, ctx))


def build_env(defines=None, unit=None, isa=None):
    active_defines = frozenset(k for k, v in (defines or {}).items() if str(v) not in ('0', ''))
    active_isa = isa if isa in ISAS else (unit if unit in ISAS else 'sse2')
    env = dict(_BUILTINS)
    env.update(ISAS)
    env['isa'] = ISAS[active_isa]
    env['ISAS'] = dict(ISAS)
    env['ALL_ISAS'] = tuple(ISAS.values())
    env['UNIT'] = unit or ''
    env['DEFINES'] = active_defines
    env['STR_TEST'] = 'STR_TEST' in active_defines
    env['defined'] = lambda name: name in active_defines
    for flag in active_defines:
        env[flag] = True
    return env


def preprocess(text, path='<string>', defines=None, unit=None, isa=None, extra_env=None):
    """Expand %directives and {{expr}} into a list of SourceLine with origin info."""
    # Fast path for plain .sk files with zero preprocessor syntax.
    if '%' not in text and '{{' not in text:
        p = str(path)
        return [SourceLine(line, p, idx + 1, '') for idx, line in enumerate(text.split('\n'))]
    raw_lines = text.split('\n')
    nodes = _parse_lines(raw_lines, str(path))
    env = build_env(defines=defines, unit=unit, isa=isa)
    if extra_env:
        env.update(extra_env)
    out = []
    _Runner(str(path)).exec_nodes(nodes, env, '', out)
    return out


def preprocess_text(text, path='<string>', defines=None, unit=None, isa=None, extra_env=None):
    """Convenience wrapper returning expanded text as a single string."""
    return '\n'.join(sl.text for sl in preprocess(text, path=path, defines=defines, unit=unit, isa=isa, extra_env=extra_env))


def main():
    ap = argparse.ArgumentParser(description='Expand .sk preprocessor directives and print result.')
    ap.add_argument('file', help='path to .sk file')
    ap.add_argument('-D', dest='defines', action='append', default=[], help='define build flag (e.g. -D STR_TEST)')
    ap.add_argument('--unit', default='', help='current compilation unit name (e.g. evex)')
    ap.add_argument('--isa', default='', help='active ISA name (e.g. sse2, sse42, avx2, evex, evex512)')
    ap.add_argument('--lines', action='store_true', help='annotate each output line with origin file:line [ctx]')
    args = ap.parse_args()
    defs = {}
    for item in args.defines:
        if '=' in item:
            k, v = item.split('=', 1)
            defs[k] = v
        else:
            defs[item] = '1'
    p = Path(args.file)
    lines = preprocess(p.read_text(), path=str(p), defines=defs, unit=args.unit, isa=args.isa or None)
    for sl in lines:
        if args.lines:
            tag = '%s:%d%s' % (Path(sl.path).name, sl.line, (' [%s]' % sl.context) if sl.context else '')
            sys.stdout.write('%-34s | %s\n' % (tag, sl.text))
        else:
            sys.stdout.write(sl.text + '\n')


if __name__ == '__main__':
    main()
