"""Small regression tests for the compiler, the generated bundles and the lab."""
import contextlib
import io
import json
import sys
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

DEV = Path(__file__).resolve().parent
sys.path.insert(0, str(DEV / 'lab'))
import lab
import rules


class BuildTest(unittest.TestCase):
    def test_pick_rules_match_the_model(self):
        self.assertEqual(rules.make_pick_asm(), (rules.ROOT / 'asm/pick_rules.S').read_text(),
                         'run python3 dev/rules.py --asm asm/pick_rules.S')

    def test_intel_host_leaves_amd_rules(self):
        src, hosts, wls, model, _, _ = rules.decide()
        without = rules.fit_model(src, hosts, wls, [m for m in model['train_machines'] if m != 'intel-n150'])
        for m, host in hosts.items():
            if 'AMD' in host['bits']:
                self.assertEqual(rules.predict_host(src, model, host), rules.predict_host(src, without, host), m)

    def test_held_out_only_in_default_fleet(self):
        with patch.object(rules, 'fit_model', side_effect=lambda *args: {}) as fit, \
                patch.object(rules, 'extract_bundles', return_value=([], None)), \
                patch.object(rules, 'HELD_OUT', {'intel-n150'}):
            _, hosts, wls, _, _, _ = rules.decide()
            self.assertIn('intel-n150', wls)
            self.assertEqual(set(fit.call_args.args[3]), set(hosts) - {'intel-n150'})
            rules.decide(fleet_dir=DEV / 'lab/fleet')
            self.assertEqual(set(fit.call_args.args[3]), set(hosts))

    def test_share_only_equal_tables(self):
        src = SimpleNamespace(slots=['fn'], params=['threshold'], unit={'f': 'sse2', 'f_jcc': 'sse2'}, bits={})
        model = {'scalar': {'fn': rules.Node(choice='f')}, 'param': {'threshold': rules.Node(choice='32')}}
        bundles, picker = rules.extract_bundles(src, model)
        self.assertEqual(len(bundles), 2)
        for bits in rules.valid_cpu_bitsets():
            idx = int(picker.predict({'bits': bits}))
            self.assertEqual(bundles[idx]['jcc'], 'JCC' in bits)
        model['param']['threshold'] = rules.Node(('bit', 'AMD'), rules.Node(choice='64'), rules.Node(choice='32'))
        bundles, picker = rules.extract_bundles(src, model)
        self.assertEqual(len(bundles), 3)
        for bits in rules.valid_cpu_bitsets():
            idx = int(picker.predict({'bits': bits}))
            self.assertEqual(bundles[idx]['params']['threshold'], '64' if 'AMD' in bits else '32')

class ProofTest(unittest.TestCase):
    def test_memcmp_returns_cover_both_choices(self):
        from proof import prove

        X, S = prove.X, prove.S
        spec = prove.MemcmpLarge(256, True)
        spec.setup(0, 1)
        st = X.State()
        cond = S.var('choose_first', S.BOOL)
        first, last = S.var('first', 64), S.var('last', 64)
        idx = S.ite(cond, first, last)
        st.gpr['rax'] = S.zext(spec.at(spec.A, spec.base, spec.a, idx), 64)
        st.loads = [(idx, 1, 0, S.TRUE)]
        self.assertEqual(list(spec.answer_cases(st, depth=0)), [st])
        left, right = spec.answer_cases(st)
        for case, guard, offset in ((left, cond, first), (right, S.not_(cond), last)):
            self.assertEqual(case.pc, [guard])
            self.assertIs(spec.answer_index(case.gpr['rax']), offset)
            self.assertIs(case.loads[0][0], offset)
        self.assertFalse(st.pc)
        self.assertIs(st.loads[0][0], idx)

    def test_memcmp_conditional_offsets_keep_priority_and_default(self):
        from proof import prove

        S = prove.S
        spec = prove.MemcmpLarge(256, True)
        low, high = S.var('low_bit', S.BOOL), S.var('high_bit', S.BOOL)
        idx = S.ite(low, S.const(64, 0), S.ite(high, S.const(64, 1), S.const(64, 64)))
        for offset, expected in ((0, low), (1, S.and_(S.not_(low), high)), (64, S.and_(S.not_(low), S.not_(high)))):
            spec.differ = lambda j: S.boolean(j.val != 256 + offset)
            self.assertEqual(spec.equal_at(None, S.add(S.const(64, 256), idx), ()), [expected])

    def test_mask_shift_and_pack(self):
        from proof import prove

        X, S = prove.X, prove.S
        machine = X.Machine(SimpleNamespace())
        st = X.fresh_state(0, [])
        st.k['k1'] = S.const(64, 0xabcdef0187654321)
        st.k['k2'] = S.const(64, 0xfedcba9812345678)
        for count in (0, 1, 32, 63, 64, 65, 255):
            machine.i_kshiftrq(st, {}, [{'reg': 'k0'}, {'reg': 'k1'}, {'imm': count}])
            self.assertEqual(st.k['k0'].val, 0xabcdef0187654321 >> count)
        machine.i_kunpckdq(st, {}, [{'reg': 'k1'}, {'reg': 'k1'}, {'reg': 'k2'}])
        self.assertEqual(st.k['k1'].val, 0x8765432112345678)

    def test_mask_logic_zero_extends_and_allows_aliases(self):
        from proof import prove

        X, S = prove.X, prove.S
        machine = X.Machine(SimpleNamespace())
        st = X.fresh_state(0, [])
        a, b = 0xabcdef0187654321, 0xfedcba9812345678
        for suffix, width in [('w', 16), ('d', 32), ('q', 64)]:
            for op, expected in [('kor', a | b), ('kand', a & b), ('kxor', a ^ b), ('knot', ~a)]:
                with self.subTest(op=op, width=width):
                    st.k['k1'] = S.const(64, a)
                    st.k['k2'] = S.const(64, b)
                    args = ['k1', 'k1'] if op == 'knot' else ['k1', 'k2', 'k1']
                    getattr(machine, 'i_' + op + suffix)(st, {}, [{'reg': k} for k in args])
                    self.assertEqual(st.k['k1'].w, 64)
                    self.assertEqual(st.k['k1'].val, expected & ((1 << width) - 1))
                    self.assertEqual(st.k['k2'].val, b)

    def test_search_reference_distinguishes_lengths_from_terminators(self):
        from proof import replay

        base = 0x10000
        data = bytearray(b'ab\0xab\0yab\0y')
        self.assertEqual(replay.search_result(['p0', 'p8'], base, data), base)
        self.assertEqual(replay.search_result(['p0', 'i8', 'p8', 'i4'], base, data), base + 4)
        self.assertEqual(replay.search_result(['p0', 'i7', 'p8', 'i4'], base, data), 0)
        self.assertEqual(replay.search_result(['p1', 'i0', 'p12', 'i0'], base, data), base + 1)

    def test_search_replay_rejects_shared_errors(self):
        from proof import replay

        args = SimpleNamespace(spec='strstr', func='str_strstr', seed=1, n=1)
        data = bytearray(b'abcabc\0bc\0')
        for result, after, bad in [(0x10001, data, 0), (0x10004, data, 1), (0x10001, data.upper(), 1)]:
            oracle = SimpleNamespace(stdin=io.StringIO(), stdout=io.StringIO(f'base 10000\n{result:x} {after.hex()}\n'))
            with self.subTest(result=result, after=after), contextlib.redirect_stdout(io.StringIO()), \
                    patch.dict(replay.GENS, {'strstr': lambda rng: (['p0', 'p7'], data)}), patch.object(replay.X, 'Machine'), \
                    patch.object(replay, 'emulate', return_value=(replay.const(64, result), after)):
                self.assertEqual(replay.replay(args, None, oracle), bad)

    def test_dispatch_threshold_is_symbolic_only_inside_the_table(self):
        from proof import prove

        X, S = prove.X, prove.S
        base = 0x10000
        image = SimpleNamespace(symbols={'str_table': base}, object_sizes={'str_table': 16},
                                section_at=lambda a: SimpleNamespace(flags=3), byte=lambda a: 42)
        machine = X.Machine(image)
        st = X.fresh_state(0, [])
        addr = S.const(64, base + 8)
        threshold = X.load(machine, st, addr, 8, 0)
        self.assertFalse(any(S.is_const(b) for b in threshold))
        self.assertEqual(threshold, X.load(machine, st, addr, 8, 0))
        self.assertFalse(st.loads)
        X.load(machine, st, addr, 9, 0)
        self.assertEqual(st.loads, [(addr, 9, 0, S.TRUE)])
        st.cmem = (base + 32, bytearray(16))
        self.assertEqual(X.load(machine, st, addr, 8, 0), [S.const(8, 42)] * 8)

    def test_masked_loads_at_page_edges(self):
        from proof import prove

        X, S = prove.X, prove.S
        machine = X.Machine(SimpleNamespace(section_at=lambda a: None))
        st = X.State()
        base = 0x10000
        vec = dict(kind='Register', reg='xmm0')
        mem = dict(kind='Memory', mem=dict(base='rsi', index=None, rip_rel=False, disp=0))
        for width in (1, 2, 4, 8):
            st.cmem = (base, bytearray(range(1, width + 1)))
            for offset in (0, 16 - width):
                with self.subTest(width=width, offset=offset):
                    st.gpr['rsi'] = S.const(64, base - offset)
                    st.k['k1'] = S.const(64, 1 << (offset // width))
                    insn = dict(mnemonic=f'vmovdqu{8 * width}', offset=0, op_mask='k1')
                    for zeroing in (True, False):
                        X.write_vec(st, 'xmm0', [S.const(8, 77)] * 16)
                        machine._vmov(st, dict(insn, zeroing=zeroing), [vec, mem], False)
                        want = bytearray([0 if zeroing else 77]) * 16
                        want[offset:offset + width] = st.cmem[1]
                        self.assertEqual(bytes(x.val for x in X.read_vec(st, 'xmm0')), want)
                    st.k['k1'] = S.const(64, -1)
                    with self.assertRaises(X.Fault):
                        machine._vmov(st, insn, [vec, mem], False)

    def test_masked_load_skips_inactive_bytes_only(self):
        from proof import prove

        X, S = prove.X, prove.S
        st = X.State()
        st.cmem = (0x10000, bytearray(1))
        machine = X.Machine(SimpleNamespace(section_at=lambda a: None))
        addr = S.const(64, 0)
        self.assertEqual(X.load(machine, st, addr, 1, 0, [S.FALSE]), [S.const(8, 0)])
        for mask in ([S.TRUE], None):
            with self.subTest(mask=mask), self.assertRaises(X.Fault):
                X.load(machine, st, addr, 1, 0, mask)
        with self.assertRaisesRegex(X.Fault, 'unknown mask'):
            X.load(machine, st, S.const(64, 0x10000), 1, 0, [S.var('unknown_lane', S.BOOL)])

    def test_masked_comparisons_read_only_active_bytes(self):
        from proof import prove

        X, S = prove.X, prove.S
        st = X.State()
        st.cmem = (0x10000, bytearray([3]))
        st.gpr['rsi'] = S.const(64, 0x10000)
        st.k['k1'] = S.const(64, 1)
        X.write_vec(st, 'xmm0', [S.const(8, 3)] * 16)
        ops = [dict(kind='Register', reg=reg) for reg in ('k2', 'xmm0')]
        ops.append(dict(kind='Memory', mem=dict(base='rsi', index=None, rip_rel=False, disp=0)))
        for mn, expected in [('vpcmpeqb', 1), ('vptestmb', 1), ('vptestnmb', 0)]:
            with self.subTest(mn=mn):
                insn = dict(mnemonic=mn, offset=0, len=1, ops=ops, op_mask='k1')
                machine = X.Machine(SimpleNamespace(section_at=lambda a: None, decode=lambda a: insn))
                machine.step(st)
                self.assertEqual(st.k['k2'].val, expected)

    def test_padded_truffle_contracts(self):
        from proof import prove

        def jump(addr):
            return dict(mnemonic='jmp', branch_target={0: 10, 10: 20}[addr])

        for suffix in ('', '_jcc'):
            with self.subTest(suffix=suffix):
                cfg = 'avx2' + suffix
                symbols = {cfg + '.' + name + suffix: addr for name, addr in [('truffle_scan32', 10), ('truffle_scan', 20)]}
                img = SimpleNamespace(symbols=symbols, decode=jump)
                self.assertEqual(prove.contract_callees('strcspn', img, 0), {10})
                self.assertEqual(prove.contract_callees('truffle_scan32', img, 10), {20})

    def test_disjoint_move_requires_the_copy_proof(self):
        from proof import prove, targets

        def decode(addr):
            if addr == 0:
                return dict(mnemonic='jmp', branch_target=10)
            return dict(mnemonic='ret')

        img = SimpleNamespace(symbols={'evex512.memcpy_evex512': 10}, decode=decode)
        self.assertEqual(prove.contract_callees('memmove', img, 0), {10})
        self.assertIn('memcpy', targets.deps('memmove', 'evex512'))
        self.assertNotIn('memcpy', targets.deps('memmove', 'avx2'))

    def test_contract_dependencies_match_both_ways(self):
        from proof import check_targets

        check = check_targets.check_dependencies
        check('memchr', set(), {'chr_loop_sse2'}, indirect=True)
        with self.assertRaisesRegex(ValueError, 'missing dependencies'):
            check('memchr', {'unexpected'}, set(), indirect=True)
        with self.assertRaisesRegex(ValueError, 'unused dependencies'):
            check('truffle_scan32', set(), {'avx2_jcc.truffle_scan_jcc'})

    def test_proof_key_distinguishes_dispatch_fields_and_prefixes(self):
        import x86
        from proof import run

        def key(opcode, off, imm=b''):
            disp = 128 + off - (len(opcode) + 4 + len(imm))
            code = opcode + disp.to_bytes(4, 'little') + imm + b'\xc3'
            img = SimpleNamespace(symbols={'chosen_cfg': 128}, object_sizes={'chosen_cfg': 424},
                                  decode=lambda a: x86.decode_one(code, 0, a),
                                  section_at=lambda a: SimpleNamespace(flags=1), byte=lambda a: 0)
            return run.fingerprint(img, 0)

        cmp_field = b'\x80\x3d'  # cmp byte ptr [rip + disp32], imm8
        self.assertNotEqual(key(cmp_field, 8, b'\x20'), key(cmp_field, 12, b'\x20'))
        self.assertNotEqual(key(cmp_field, 12, b'\x20'), key(b'\x64' + cmp_field, 12, b'\x20'))
        jump = b'\xff\x25'  # jmp qword ptr [rip + disp32]
        self.assertNotEqual(key(jump, 16), key(b'\x3e' + jump, 16))

    def test_proof_key_depends_on_registers_preserved_by_callee(self):
        import x86
        from proof import prove, run

        def key(body):
            # str_strlcpy calls str_strlen at offset 6, then returns.
            code = b'\xe8\x01\0\0\0\xc3' + body + b'\xc3'
            img = SimpleNamespace(symbols={'str_strlcpy': 0, 'str_strlen': 6}, names={6: 'str_strlen'},
                                  decode=lambda a: x86.decode_one(code, 0, a))
            return run.proof_key(img, 'strlcpy', 'str_strlcpy')

        base = key(b'')
        self.assertIn(base, {key(b'\x90')})  # NOP leaves the call contract unchanged
        self.assertNotEqual(base, key(b'\x45\x31\xd2'))  # xor r10d, r10d

    def test_strpbrk_requires_span_at_input_start(self):
        from proof import prove

        X, S = prove.X, prove.S
        for offset, violation in ((0, S.FALSE), (1, S.TRUE)):
            spec = prove.OverStrpbrk(0, True)
            spec.setup(0, 1)
            st = X.State()
            st.regions = spec.regions
            st.gpr['rax'] = S.const(64, 0)
            spec.log(st, 'strcspn', spec.s, S.const(64, offset), S.const(64, 0))
            out, _ = spec.obligations(st)
            self.assertEqual(dict(out)['strcspn from the start of the string'], [violation])
            st.gpr.update(rdi=spec.set.base, rsi=spec.set.base, rsp=S.const(64, 8))
            with self.assertRaisesRegex(prove.Failure, 'input string'):
                spec.c_strcspn(None, st)

    def test_shared_slots_require_matching_addresses(self):
        from proof import node, targets

        size = node.layout.BUNDLE_SIZE
        names = [targets.FUNCS['strlen'][c] for c in targets.CONFIGS]
        symbols = {name: 100 + min(i, 4) for i, name in enumerate(names)}
        data = bytearray(len(names) * size)
        offset = next(off for name, off, *_ in node.layout.BUNDLE if name == 'strlen')
        for i, name in enumerate(names):
            data[i * size + offset] = symbols[name]
        img = SimpleNamespace(symbols={**symbols, 'str_bundles': 0}, names={a: n for n, a in symbols.items()},
                              object_sizes={'str_bundles': len(data)}, byte=data.__getitem__)
        self.assertEqual(list(node.slot_implementations(img, 'strlen')), names)
        data[4 * size + offset] = symbols[names[0]]
        self.assertEqual(list(node.slot_implementations(img, 'strlen'))[4], names[0])
        img.object_sizes['str_bundles'] -= size
        with self.assertRaisesRegex(ValueError, 'str_bundle layout'):
            list(node.slot_implementations(img, 'strlen'))

    def test_bcmp_requires_memcmp_slot(self):
        from proof import node

        def jump(addr):
            slot = 'memcmp' if addr == 16 else wrapper_slot
            disp = 256 + node.table_slots().index(slot) * 8 - (addr + 6)
            op = dict(kind='Memory', mem=dict(rip_rel=True, disp=disp, size=8))
            return dict(mnemonic='jmp', offset=addr, len=6, ops=[op], flow='IndirectBranch')

        img = SimpleNamespace(symbols={'str_bcmp': 0, 'str_memcmp': 16, 'str_table': 256},
                              names={16: 'str_memcmp'}, decode=jump)
        with patch.object(node, 'slot_implementations', return_value=['base.memcmp_sse2']):
            wrapper_slot = 'memcmp'
            self.assertEqual(list(node.derived_requirements(img, 'bcmp', 'str_bcmp')), [('base.memcmp_sse2', 'memcmp')])
            wrapper_slot = 'memcpy'
            with self.assertRaisesRegex(ValueError, 'expected the memcmp slot'):
                list(node.derived_requirements(img, 'bcmp', 'str_bcmp'))

    def test_span_call_must_match_the_entry_jump(self):
        from proof import node, prove

        def indirect(pc, mnemonic, slot):
            disp = 256 + node.table_slots().index(slot) * 8 - (pc + 6)
            op = dict(kind='Memory', mem=dict(rip_rel=True, disp=disp, size=8))
            return dict(mnemonic=mnemonic, offset=pc, len=6, ops=[op])

        code = {0: indirect(0, 'call', 'strcspn'), 16: indirect(16, 'jmp', 'strcspn')}
        img = SimpleNamespace(symbols={'str_table': 256, 'str_strcspn': 16}, decode=code.__getitem__)
        self.assertEqual(prove.span_call_entry(img, 0), 16)
        for key, value in (('disp', 1), ('seg', 'fs'), ('size', 4), ('rip_rel', False)):
            with patch.dict(code[0]['ops'][0]['mem'], {key: value}):
                self.assertIsNone(prove.span_call_entry(img, 0))
        for key in ('lock', 'notrack'):
            for pc in (0, 16):
                with patch.dict(code[pc], {key: True}):
                    self.assertIsNone(prove.span_call_entry(img, 0))
        code[16] = indirect(16, 'jmp', 'strspn')
        self.assertIsNone(prove.span_call_entry(img, 0))
        code[16] = indirect(16, 'call', 'strcspn')
        self.assertIsNone(prove.span_call_entry(img, 0))

    def test_smoke_report_requires_both_alignments(self):
        from proof import report

        case = next(c for c in report.targets.SMOKE if c[0] == 'strcpy_evex512')
        name, func, spec, _ = case
        first = dict(func=func, spec=spec, result='proved', classes=64, align=0, max='induct', paths=1, seconds=0)
        last = dict(first, align=63)
        with tempfile.TemporaryDirectory() as tmp, patch.object(report.targets, 'SMOKE', [case]), \
                patch.object(sys, 'argv', ['report.py', '--build', tmp, '--check-smoke']), contextlib.redirect_stdout(io.StringIO()):
            path = Path(tmp) / 'proof/asm' / (name + '.txt')
            path.parent.mkdir(parents=True)
            for rows, rc in [([first], 1), ([first, first], 1), ([first, dict(last, prefix='0')], 1),
                             ([first, dict(last, max=256)], 1), ([last, first], 0)]:
                path.write_text(''.join('RESULT ' + json.dumps(row) + '\n' for row in rows))
                with self.subTest(rows=rows), self.assertRaises(SystemExit) as result:
                    report.main()
                self.assertEqual(result.exception.code, rc)
        self.assertFalse(report.extended_complete([first], 64))

    def test_undecided_rewrite_is_not_a_pass(self):
        from proof import check_smt

        smt = check_smt.S
        out = io.StringIO()
        with patch.object(smt, 'INCREMENTAL', False), patch.object(smt, 'TIMEOUT'), patch.object(smt, 'Solver') as solver, \
                patch.object(sys, 'argv', ['check_smt.py', '--n', '10']), contextlib.redirect_stdout(out):
            solver.return_value.check.return_value = 'unknown'
            with self.assertRaises(SystemExit) as result:
                check_smt.main()
            self.assertTrue(smt.INCREMENTAL)
            solver.return_value.close.assert_called_once_with()
            self.assertNotEqual(result.exception.code, 0)
            self.assertIn('undecided', out.getvalue())
            self.assertNotIn('agree', out.getvalue())

    def test_interval_comparisons_bypass_folding(self):
        from proof import check_smt

        smt = check_smt.S
        term = smt.band(smt.var('source', 64), smt.const(64, 63))
        with patch.object(smt, 'interval', side_effect=AssertionError('circular interval check')):
            query = check_smt.outside(term, (0, 0))
        self.assertEqual(query.op, 'or_b')
        self.assertEqual([part.op for part in query.args], ['slt', 'slt'])
        self.assertIs(query.args[0].args[0], term)
        self.assertIs(query.args[1].args[1], term)

    def test_rewrite_retries_with_the_original_alignment(self):
        from proof import check_smt

        smt = check_smt.S
        base = smt.concat(smt.var('aligned_hi', 58), smt.const(6, 0))
        original = check_smt.raw('and', 64, base, smt.const(64, 63))
        free = {base.id: smt.var('free', 64)}
        for answer in ('sat', 'unknown', 'unsat'):
            queries = []

            def check(cond, **kw):
                queries.append(smt.variables(cond))
                return answer if len(queries) == 1 else 'unsat'

            with self.subTest(answer=answer):
                result = check_smt.difference(SimpleNamespace(check=check), smt.const(64, 0), original, free)
                self.assertEqual(result, 'unsat')
                self.assertEqual(queries, [{'free'}] if answer == 'unsat' else [{'free'}, {'aligned_hi'}])

    def test_strcpy_frontier(self):
        from proof import prove

        smt = prove.S

        def accepted(offset, end, kernel='strcpy_long_evex512'):
            checks, copied = prove.strcpy_frontier(smt.const(64, 4096 + offset), smt.const(64, 4096 + end), kernel)
            return all(cond is smt.TRUE for _, cond in checks), copied is smt.TRUE

        for offset in range(64):
            with self.subTest(offset=offset):
                self.assertEqual(accepted(offset, 256), (True, True))
                self.assertEqual(accepted(offset, 256, 'jcc.strcpy_long_evex512'), (True, True))
                self.assertEqual(accepted(offset, 256, 'strcpy_long_avx2'), (False, False))
                for wrong in (192, 224, 240, 272, 320):
                    self.assertEqual(accepted(offset, wrong), (False, False))
        for end in (16, 32, 64, 128):
            self.assertEqual(accepted(0, end), (True, False))
        for end in (0, 15, 17, 48, 144):
            self.assertEqual(accepted(0, end), (False, False))

    def test_source_aligned_copy_frontier(self):
        from proof import prove

        X, S = prove.X, prove.S
        for cls, step in ((prove.CopyOf, 256), (prove.CopyOb, -256)):
            spec = cls(0, True)
            args, _ = spec.setup(0, 1)
            start = X.fresh_state(0, args, spec.regions, spec.aliases)
            offset = S.band(S.neg(spec.s), S.const(64, 63))
            lo = S.add(spec.d, offset)
            start.gpr['rax'] = lo
            end = start.copy()
            end.gpr['rax'] = S.add(lo, S.const(64, step))
            end.stores = [(S.add(lo, S.const(64, i)), 64, 0, S.TRUE, []) for i in (192, 128, 64, 0)]
            prover = prove.Prover(SimpleNamespace(verbose=False), None, spec, None, 0)
            prover.stabilizing = True
            with patch.object(prover, 'candidates', return_value=[]):
                gen = prover.generalize(start, end).gen
                self.assertIs(gen['a1'], lo)
                self.assertEqual(gen['step'], 256)
                self.assertEqual(gen['down'], step < 0)

                end.stores[0] = (spec.s, 64, 0, S.TRUE, [])
                with self.assertRaisesRegex(prove.Failure, 'no frontier'):
                    prover.generalize(start, end)

    def test_loop_load_needs_a_bound_and_every_byte_of_the_block(self):
        from proof import prove

        smt = prove.S
        spec = prove.StrnlenLarge(0, True)
        spec.setup(0, 1)
        f = smt.add(spec.s, smt.const(64, 256))
        matches = [spec.at(smt.const(64, 256 + i)) for i in range(256)]
        recent = smt.not_(matches[0])
        st = SimpleNamespace(front_lo=f, pc=[recent], gen={'step': 256, 'pc': 0})
        bad = smt.var('bad_load', smt.BOOL)
        tail = smt.add(f, smt.zext(spec.byte(f), 64))
        for size, load in [(0, f), (128, smt.add(f, smt.const(64, 128))), (256, smt.add(f, smt.const(64, 256))), (128, tail)]:
            for bound, last in [('unsat', 'unsat'), ('unknown', 'unsat'), ('sat', 'unsat'), ('unsat', 'unknown'), ('unsat', 'sat')]:
                seen, full = set(), []

                def check(*conds, **kw):
                    if kw.get('keep'):
                        full.append(conds)
                        return 'unsat'
                    self.assertTrue(kw['bare'])
                    if conds == (bad,):
                        return 'sat'
                    if conds[-1] is bad:
                        self.assertEqual(conds[:-2], (recent,) if load is tail else ())
                        limit = conds[-2].args
                        stop = smt.add(spec.s, spec.z)
                        self.assertIn(smt.ult(spec.z, smt.const(64, 256)), limit)
                        self.assertIn(smt.ult(stop, spec.s), limit)
                        self.assertIn(smt.ule(smt.add(f, smt.const(64, size)), stop), limit)
                        self.assertEqual(smt.eq(spec.z, spec.n) in limit, bool(size))
                        return bound
                    self.assertIs(conds[0], recent)
                    chunk = conds[1].args
                    self.assertLessEqual(len(chunk), prove.CHUNK)
                    seen.update(chunk)
                    return last if matches[size - 1] in chunk else 'unsat'

                with self.subTest(size=size, tail=load is tail, bound=bound, last=last):
                    p = prove.Prover(SimpleNamespace(), None, spec, SimpleNamespace(check=check, assumed=[]), 0)
                    p.never(st, [bad], 'load', load=load)
                    self.assertEqual(seen, set(matches[:size]) if bound == 'unsat' else set())
                    ok = bound == 'unsat' and (not size or last == 'unsat')
                    self.assertEqual(full, [] if ok else [(recent, bad)])

    def test_stop_bound_requires_every_chunk_of_the_alternative(self):
        from proof import prove

        smt = prove.S
        bits = [smt.var(f'byte_{i}', smt.BOOL) for i in range(2 * prove.CHUNK + 1)]
        slow = smt.var('gap', smt.BOOL)
        span = prove.Alt([[[slow]]], lazy=lambda: [[[smt.or_(*bits)]]])
        spec = SimpleNamespace(z=smt.var('stop', 64), at=None)
        st = SimpleNamespace(front_lo=None, pc=[], rip=42)
        for last in ('unsat', 'unknown', 'sat'):
            seen = set()

            def check(cond, **kw):
                if cond is slow:
                    return 'unknown'
                chunk = cond.args if cond.op == 'or_b' else (cond,)
                self.assertLessEqual(len(chunk), prove.CHUNK)
                seen.update(chunk)
                return last if bits[-1] in chunk else 'unsat'

            with self.subTest(last=last), patch.object(prove, 'span', return_value=span):
                p = prove.Prover(SimpleNamespace(verbose=False), None, spec, SimpleNamespace(check=check), 0)
                lemma = p.no_stop_below(st, smt.const(64, len(bits)))
                self.assertEqual(lemma is not None, last == 'unsat')
                self.assertEqual(seen, set(bits))


class LabTest(unittest.TestCase):
    def test_compare_local_and_multi_host(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(lab, 'RUNS', Path(tmp)):
            for name in ('before', 'after/local/r0', 'after/local/r1'):
                path = Path(tmp) / name
                path.mkdir(parents=True)
                ratio = 0 if name == 'before' else -100000
                (path / 'out.txt').write_text('A what=full net_ppm=10000 ratio_ppm=10000 se_ppm=0\n'
                                               f'A what=full net_ppm={ratio} ratio_ppm={ratio} se_ppm=100\n')
            args = SimpleNamespace(a='before', b='after', hosts='')
            with contextlib.redirect_stdout(io.StringIO()) as out:
                self.assertEqual(lab.compare(args), 0)
            self.assertIn('2 runs', out.getvalue())
            self.assertIn('-9.52%', out.getvalue())
            self.assertIn('FASTER', out.getvalue())
            args.hosts = 'missing'
            with self.assertRaises(SystemExit):
                lab.compare(args)
            args.hosts = 'local'
            (Path(tmp) / 'after/local/r1/out.txt').write_text('V done bad=1\n')
            with self.assertRaisesRegex(SystemExit, 'validation failed'):
                lab.compare(args)

    def test_portable_fleet_output(self):
        import lzma
        import shutil
        import subprocess

        sample = 'V done bad=0\nW slot=memcpy\nA what=geomean runs=0\nE sink=0x1\n'
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            package = root / 'str probe'
            package.mkdir()
            runner = shutil.copy(DEV / 'lab/run-fleet', package)
            bench = package / 'bench'
            bench.write_text('#!/bin/sh\ncat sample\n')
            bench.chmod(0o755)
            for data in (sample.replace('bad=0', 'bad=1'), sample.split('E sink')[0], sample):
                (root / 'sample').write_text(data)
                run = subprocess.run([runner], cwd=root, capture_output=True)
                self.assertEqual(run.returncode == 0, data == sample, run.stdout + run.stderr)
                self.assertEqual(len(list(root.glob('*.txt.xz'))), int(data == sample))
            self.assertEqual(lzma.decompress(next(root.glob('*.txt.xz')).read_bytes()), sample.encode())

    def test_import_fleet_bridges_through_glibc(self):
        import import_fleet
        lines = ['C slot=s where=mix cands=s_avx2,jcc.s_sse2,s_glibc reach=1 of=1',
                 'T slot=s where=mix stage=3 cand=jcc.s_sse2 leader=s_glibc runs=10 ratio_ppm=500 se_ppm=30 verdict=slower',
                 'T slot=s where=mix stage=4 cand=s_glibc leader=s_avx2 runs=20 ratio_ppm=200 se_ppm=40 verdict=-',
                 'W slot=s where=mix winner=s_glibc best=s_glibc ties=s_glibc decided=1 challengers=2',
                 'K name=x sym=x size=1 sha=0']
        out = import_fleet.convert(lines, {'s': {'s_avx2', 's_sse2'}})
        self.assertEqual(out, ['C slot=s where=mix cands=s_avx2,jcc.s_sse2 reach=1 of=1',
                               'W slot=s where=mix winner=s_avx2 best=s_avx2 ties=s_avx2 decided=1 challengers=2',
                               'T slot=s where=mix stage=3 cand=jcc.s_sse2 leader=s_avx2 runs=10 ratio_ppm=700 '
                               'se_ppm=50 verdict=-'])

    def test_wide_thresholds_without_training_samples(self):
        src = rules.Sources(DEV.parent)
        model = rules.fit_model(src, {}, {}, [])
        trees = model['class']
        bits = frozenset({'SSE42', 'AVX2', 'AVX512', 'ZMM', 'ERMS', 'FSRM', 'L3_INCL'})
        bundles, picker = rules.extract_bundles(src, model)
        self.assertEqual(bundles[int(picker.predict({'bits': bits}))]['name'], 'evex512')
        self.assertTrue(rules.depends_on_k(trees['fill']))
        self.assertIsNone(rules.const_for_bits(trees['copy_ob'], bits))

        host = {'bits': bits, 'l2_log2': 16, 'l3_share_log2': 20}
        self.assertEqual(rules.compress_regimes(trees['copy_no'], host, 9, spill=True)[0][:2],
                         ['copy_no_rep_avx2', 'copy_no_nt2_evex512'])
        for log2 in (19, 22):
            host = {'bits': bits, 'l2_log2': log2, 'l3_log2': 24, 'l3_share_log2': 20}
            copy = trees['copy_no']
            fns, cuts = rules.compress_regimes(copy, host, 9, spill=True)
            self.assertEqual(cuts, [1 << (log2 - 7), 1 << 21])
            self.assertEqual(fns, ['copy_of_loop_evex512', 'copy_no_rep_avx2', 'copy_no_nt2_evex512'])
            self.assertEqual(copy.predict(host, 20), 'copy_no_rep_avx2')
            for k in range(21, 64):
                self.assertEqual(copy.predict(host, k), 'copy_no_nt2_evex512')
            forward = trees['copy_of']
            for k, mode in ((log2 - 8, 'loop'), (log2 - 7, 'rep'), (log2 - 4, 'rep'),
                            (log2 - 3, 'loop'), (20, 'loop'), (21, 'rep'), (22, 'rep'), (23, 'nt')):
                self.assertEqual(forward.predict(host, k), f'copy_of_{mode}_evex512')
            host['bits'] = bits - {'L3_INCL'}
            host['l3_share_log2'] = log2 + 1
            self.assertEqual(trees['copy_no'].predict(host, log2 - 7), 'copy_no_rep_avx2')
            self.assertEqual(copy.predict(host, log2 + 2), 'copy_no_rep_avx2')
            self.assertEqual(copy.predict(host, log2 + 3), 'copy_no_nt2_evex512')
            self.assertEqual(forward.predict(host, log2 - 4), 'copy_of_loop_evex512')
            self.assertEqual(forward.predict(host, log2 + 3), 'copy_of_loop_evex512')
            self.assertEqual(forward.predict(host, log2 + 4), 'copy_of_rep_evex512')

        for flags, nt in (({'FSRM'}, 27), ({'FSRS', 'FZRM'}, 25), ({'FSRM', 'FSRS', 'FZRM'}, 27)):
            host = {'bits': (bits - {'L3_INCL', 'FSRM'}) | flags, 'l2_log2': 21, 'l3_share_log2': 25}
            rep = 12 if 'FSRM' in flags else 13
            self.assertEqual(copy.predict(host, rep - 1), 'copy_of_loop_evex512')
            self.assertEqual(copy.predict(host, rep), 'copy_no_rep_avx2')
            self.assertEqual(copy.predict(host, nt - 1), 'copy_no_rep_avx2')
            self.assertEqual(copy.predict(host, nt), 'copy_no_nt2_evex512')
            self.assertEqual(forward.predict(host, 11), 'copy_of_loop_evex512')
            self.assertEqual(forward.predict(host, 12), 'copy_of_rep_evex512')

        for log2 in (21, 24, 28):
            host = {'bits': bits, 'l3_log2': log2}
            fns, cuts = rules.compress_regimes(trees['copy_ob'], host, 9)
            self.assertEqual(cuts[0], 1 << (log2 - 2))
            self.assertEqual(fns[:2], ['copy_ob_loop_evex512', 'copy_ob_nt_evex512'])
            fns, cuts = rules.compress_regimes(trees['chr'], host, 9)
            self.assertEqual(cuts, [(1 << 64) - 1] * rules.STR_CUTS)
            self.assertEqual(fns, ['chr_loop_evex512'] * rules.STR_REGIMES)
            fns, cuts = rules.compress_regimes(trees['fill'], host, 9)
            self.assertEqual(cuts[0], 1 << (log2 - 2))
            self.assertEqual(fns[:2], ['fill_loop_evex512', 'fill_nt_evex512'])

        amd = (bits - {'L3_INCL'}) | {'AMD', 'FAST_REP'}
        forward = trees['copy_of']
        zen4 = amd - {'FAST_REP'}
        zen4_host = {'bits': zen4, 'l2_log2': 20, 'l3_share_log2': 21, 'l3_log2': 25}
        self.assertEqual(trees['chr'].predict(zen4_host, 20), 'chr_loop_evex512')
        self.assertEqual(trees['chr'].predict(zen4_host, 21), 'chr_loop_evex')
        self.assertEqual(trees['chr'].predict(dict(zen4_host, bits=amd), 21), 'chr_loop_evex512')
        self.assertNotIn('rep', trees['copy_no'].predict(zen4_host, 16))
        self.assertNotIn('rep', trees['copy_of'].predict(zen4_host, 16))
        for flags in (zen4, zen4 - {'AVX512', 'ZMM'}):
            host = {'bits': flags, 'l2_log2': 20, 'l3_share_log2': 22}
            self.assertEqual(rules.kernel_mode('copy_no', copy.predict(host, 23)), 'loop')
            self.assertEqual(rules.kernel_mode('copy_no', copy.predict(host, 24)), 'nt')
        self.assertEqual(rules.const_for_bits(trees['copy_ob'], amd), 'copy_ob_loop_evex512')
        self.assertIsNone(rules.const_for_bits(forward, amd))
        for l2 in (19, 20):
            share = l2 + 3
            host = {'bits': amd, 'l2_log2': l2, 'l3_share_log2': share}
            self.assertEqual(trees['copy_ob'].predict(host, 9), 'copy_ob_loop_evex512')
            self.assertEqual(trees['copy_no'].predict(host, share), 'copy_of_loop_evex512')
            self.assertEqual(trees['copy_no'].predict(host, share + 1), 'copy_no_nt_evex')
            fill = trees['fill']
            for k, kernel in ((l2 - 7, 'fill_loop_evex512'), (l2 - 6, 'fill_rep'), (21, 'fill_rep'),
                              (22, 'fill_loop_evex'), (share, 'fill_loop_evex'), (share + 1, 'fill_rep')):
                self.assertEqual(fill.predict(host, k), kernel)
            for k, mode in ((l2 - 8, 'loop'), (l2 - 7, 'rep'), (share - 2, 'rep'),
                            (share - 1, 'loop'), (share + 1, 'loop'), (share + 2, 'rep')):
                self.assertEqual(forward.predict(host, k), f'copy_of_{mode}_evex512')
            self.assertNotEqual(fill.predict(dict(host, bits=zen4), 22), 'fill_loop_evex')
            host['l3_share_log2'] -= 1
            self.assertNotEqual(forward.predict(host, l2 - 7), 'copy_of_rep_evex512')
            self.assertEqual(fill.predict(host, 22), 'fill_rep')

    def test_n150_copy_thresholds(self):
        trees = rules.fit_model(rules.Sources(DEV.parent), {}, {}, [])['class']
        bits = frozenset({'SSE42', 'AVX2', 'ERMS', 'FSRM'})
        for l2 in (20, 21):
            host = dict(bits=bits, l2_log2=l2, l3_log2=l2 + 2, l3_share_log2=l2)
            self.assertEqual(trees['copy_no'].predict(host, l2 - 8), 'copy_no_loop_avx2')
            self.assertEqual(trees['copy_no'].predict(host, l2 - 7), 'copy_no_rep_avx2')
            for fam in ('copy_no', 'copy_of', 'copy_ob'):
                cached = '_rep_avx2' if fam == 'copy_no' else '_loop_sse2'
                self.assertEqual(trees[fam].predict(host, l2 - 1), fam + cached)
                self.assertEqual(trees[fam].predict(host, l2), fam + '_nt_avx2')
                self.assertEqual(trees[fam].predict(host, l2 + 3), fam + '_nt_avx2')
            for other in (dict(host, bits=bits | {'FSRS'}), dict(host, bits=bits | {'AVX512'}),
                          dict(host, l3_share_log2=l2 + 1), dict(host, l3_log2=l2 + 3)):
                self.assertEqual(trees['copy_no'].predict(other, l2), 'copy_no_rep_avx2')
                for fam in ('copy_of', 'copy_ob'):
                    self.assertNotEqual(trees[fam].predict(other, l2), fam + '_nt_avx2')

    def test_amd_fill_until_l2(self):
        bits = frozenset({'SSE42', 'AVX2', 'AMD', 'ERMS', 'FSRM'})
        host = dict(bits=bits, l1_log2=15, l2_log2=19, l3_log2=24, l3_share_log2=21)
        samples = {f'fill.{k}': {'fill_rep': (0, 0.01, 0), 'fill_loop_avx2': (1, 0.01, 1)} for k in range(9, 24)}
        model = rules.fit_model(rules.Sources(DEV.parent), {'zen': host}, {'zen': samples}, ['zen'])
        fill = model['class']['fill']
        for flags, l2, isa in ((bits, 19, 'avx2'), (bits | {'AVX512', 'ZMM'}, 20, 'evex512')):
            fns, cuts = rules.compress_regimes(fill, dict(host, bits=flags | {'FAST_REP'}, l2_log2=l2), 9)
            self.assertEqual(cuts, [4096, 1 << l2])
            self.assertEqual(fns, ['fill_rep', f'fill_loop_{isa}', 'fill_rep'])
            fns, cuts = rules.compress_regimes(fill, dict(host, bits=flags, l2_log2=l2), 9)
            self.assertEqual(cuts[0], 4096)
            self.assertEqual(fns[:2], ['fill_rep', f'fill_loop_{isa}'])
            self.assertEqual(fill.predict(dict(host, bits=flags, l2_log2=l2), 26), f'fill_loop_{isa}')
        for flag in ('AMD', 'FSRM'):
            self.assertEqual(fill.predict(dict(host, bits=bits - {flag}), 12), 'fill_rep')

    def test_rules_capability_and_fsrm_guards(self):
        hosts = {
            'amd': {'bits': frozenset({'SSE42', 'AVX2', 'AVX512', 'ZMM', 'ERMS', 'FSRM', 'AMD'}), 'l1_log2': 16, 'l2_log2': 19, 'l3_log2': 24},
            'intel': {'bits': frozenset({'SSE42', 'AVX2', 'ERMS'}), 'l1_log2': 15, 'l2_log2': 18, 'l3_log2': 25},
        }
        cands = ['copy_no_loop_sse2', 'copy_no_loop_avx2', 'copy_no_loop_evex', 'copy_no_rep']
        needs = {
            'copy_no_loop_sse2': frozenset(),
            'copy_no_loop_avx2': frozenset({'SSE42', 'AVX2'}),
            'copy_no_loop_evex': frozenset({'SSE42', 'AVX2', 'AVX512'}),
            'copy_no_rep': frozenset({'ERMS'}),
        }
        # AMD prefers vector loop, Intel prefers ERMS; FSRM must never be used backwards to forbid REP.
        samples = [
            ('amd', 14, 1.0, {'copy_no_loop_avx2': (0.0, 0.005, 0.0), 'copy_no_loop_evex': (0.05, 0.005, 0.04),
                              'copy_no_rep': (0.20, 0.005, 0.19), 'copy_no_loop_sse2': (0.10, 0.005, 0.09)}),
            ('intel', 14, 1.0, {'copy_no_rep': (0.0, 0.005, 0.0), 'copy_no_loop_avx2': (0.20, 0.005, 0.19),
                                'copy_no_loop_sse2': (0.25, 0.005, 0.24)}),
        ]
        tree = rules.fit_scalar_optimal(samples, hosts, cands, needs, lam=0.05)
        intel_fsrm = {'bits': frozenset({'SSE42', 'AVX2', 'AVX512', 'ERMS', 'FSRM'}), 'l1_log2': 15, 'l2_log2': 20, 'l3_log2': 25}
        self.assertEqual(tree.predict(hosts['amd']), 'copy_no_loop_avx2')
        self.assertEqual(tree.predict(hosts['intel']), 'copy_no_rep')
        self.assertEqual(tree.predict(intel_fsrm), 'copy_no_rep')

        # Unmeasured !ZMM must fall back to evex rather than evex512 on store-heavy kernels.
        z_cands = ['memcpy_sse2', 'memcpy_avx2', 'memcpy_evex', 'memcpy_evex512']
        z_needs = {
            'memcpy_sse2': frozenset(),
            'memcpy_avx2': frozenset({'SSE42', 'AVX2'}),
            'memcpy_evex': frozenset({'SSE42', 'AVX2', 'AVX512'}),
            'memcpy_evex512': frozenset({'SSE42', 'AVX2', 'AVX512', 'ZMM'}),
        }
        z_samples = [('amd', None, 1.0, {'memcpy_evex512': (0.0, 0.005, 0.0), 'memcpy_evex': (0.04, 0.005, 0.03),
                                         'memcpy_avx2': (0.08, 0.005, 0.07), 'memcpy_sse2': (0.12, 0.005, 0.11)})]
        z_tree = rules.fit_scalar_optimal(z_samples, hosts, z_cands, z_needs, lam=0.008)
        self.assertEqual(z_tree.predict(hosts['amd']), 'memcpy_evex512')
        self.assertEqual(z_tree.predict({'bits': frozenset({'SSE42', 'AVX2', 'AVX512'})}), 'memcpy_evex')

        diffs = rules.diff_predictions(
            {'memcpy': 'a', 'copy_no.10': 'x', 'copy_no.11': 'x', 'copy_no.12': 'y'},
            {'memcpy': 'b', 'copy_no.10': 'z', 'copy_no.11': 'z', 'copy_no.12': 'y'},
        )
        self.assertEqual(diffs, ['memcpy: a -> b', 'copy_no[10..11]: x -> z'])

    def test_emu_determinism_validity_and_microarch_properties(self):
        import emu
        import workload as wm

        src1, dst1 = wm.Pool(8 << 20), wm.Pool(wm.DST_SIZE)
        recs1 = emu.generate_emu(src1, dst1, wm.SRC_SIZE, wm.DST_SIZE, wm.BIG_POOL, seed=42, total_calls=32768, phase_len=4096)
        src2, dst2 = wm.Pool(8 << 20), wm.Pool(wm.DST_SIZE)
        recs2 = emu.generate_emu(src2, dst2, wm.SRC_SIZE, wm.DST_SIZE, wm.BIG_POOL, seed=42, total_calls=32768, phase_len=4096)
        self.assertEqual(recs1, recs2)
        self.assertEqual(bytes(src1.data[:src1.pos]), bytes(src2.data[:src2.pos]))

        # Every record must pass bench.c's exact contract check in workload.verify()
        wm.verify(src1.data, dst1.data, recs1, full_from=0)

        sig = emu.extract_signature(recs1, bytes(src1.data))
        self.assertGreater(sig['self_trans'], 0.60)
        self.assertGreater(sig['sz_ac'][1], 0.65)
        self.assertGreater(sig['locality'][0], 0.70)
        self.assertGreater(sig['cl_locality'][0], 0.35)
        # Broad diagnostic coverage: core + derived ops present
        ops_present = {r[0] for r in recs1}
        for req in ('memcpy', 'memmove', 'memmove_overlap', 'memset', 'memcmp', 'strlen', 'strcmp', 'memchr', 'strcpy', 'strcspn', 'strstr'):
            self.assertIn(req, ops_present)

    def test_emu_structural_fidelity_beats_iid(self):
        import emu
        import workload as wm

        if not wm.REAL_PACK.exists():
            self.skipTest('real_calls.bin.xz not present')
        src, dst, trace, calls, blocks, _ = wm.generate(seed=1, records=32768)
        seg_map = {name: (first, count) for name, first, count, _, _ in blocks}
        sig_full = emu.extract_signature(trace[seg_map['full'][0]:seg_map['full'][0] + seg_map['full'][1]], src)
        sig_real = emu.extract_signature(trace[seg_map['real'][0]:seg_map['real'][0] + seg_map['real'][1]], src)
        sig_emu = emu.extract_signature(trace[seg_map['emu'][0]:seg_map['emu'][0] + seg_map['emu'][1]], src)
        d_emu = emu.structural_distance(sig_emu, sig_real)
        d_full = emu.structural_distance(sig_full, sig_real)
        self.assertLess(d_emu['total'], 0.25)
        self.assertLess(d_emu['total'] * 1.8, d_full['total'])
        self.assertLess(d_emu['locality'] * 2.5, d_full['locality'])
        self.assertLess(d_emu['markov'] * 2.0, d_full['markov'])

    def test_fleet_strict_validation(self):
        import objective

        src = rules.Sources(DEV.parent)
        facts = src.bits['SSE42'] | src.bits['AVX2'] | src.bits['ERMS']
        bits = {name for name, val in src.bits.items() if facts & val}
        exp_map = src.expected_slots(bits)

        def render_run(drop_meta=(), drop_val=False, bad_val=False, extra_slots=(), drop_slots=(),
                       extra_cand=None, drop_cand=None, drop_t_cand=None, bad_skip=None):
            lines = ['H facts=0x%x config=avx2' % facts]
            meta = {
                'started': '1700000000',
                'vendor': '0x756e6547:0x49656e69:0x6c65746e',
                'eax1': '0x000406f1',
                'ecx1': '0x7ffefbff',
                'ebx7': '0x021cbfbb',
                'ecx7': '0x00000000',
                'edx7': '0x9c000400',
                'eax7_1': '0x00000000',
                'ecx81': '0x00000121',
                'eax821': '0x00000000',
                'l1d_kb': '32',
                'l2_kb': '256',
                'l3_kb': '16384',
                'l3_sharing': '16',
                'cache_flags': '0x2',
                'fsrm': '0',
                'fsrs': '0',
                'fzrm': '0',
                'l3_incl': '1',
            }
            for k, v in meta.items():
                if k not in drop_meta:
                    lines.append('F key=%s value=%s' % (k, v))
            if not drop_val:
                lines.append('V done bad=%d' % (1 if bad_val else 0))
            for slot, exp in sorted(exp_map.items()):
                if slot in drop_slots:
                    continue
                cs = sorted(exp)
                if extra_cand and extra_cand[0] == slot:
                    cs = cs + [extra_cand[1]]
                if drop_cand and drop_cand[0] == slot:
                    cs = [c for c in cs if c != drop_cand[1]]
                lines.append('C slot=%s where=class cands=%s' % (slot, ','.join(cs)))
                if len(cs) < 2:
                    continue
                if bad_skip == slot:
                    lines.append('S slot=%s where=none reach=0 focus=0 under=1000' % slot)
                    continue
                t_cs = [c for c in cs if not (drop_t_cand and drop_t_cand == (slot, c))]
                leader = t_cs[0]
                for c in t_cs[1:]:
                    lines.append('T slot=%s where=class stage=1 cand=%s leader=%s runs=10 ratio_ppm=1000 se_ppm=100 verdict=slower' % (slot, c, leader))
                lines.append('W slot=%s where=class winner=%s best=%s ties=- decided=%d challengers=%d' % (slot, leader, leader, len(t_cs) - 1, len(t_cs) - 1))
            for slot in extra_slots:
                lines.append('C slot=%s where=trace cands=foo_sse2,foo_avx2' % slot)
            return '\n'.join(lines) + '\n'

        def check_ok(text):
            with tempfile.TemporaryDirectory() as tmp:
                p = Path(tmp)
                (p / 'test-host.txt').write_text(text)
                rules.decide(DEV.parent, p, expected_slugs={'test-host'})

        def check_fail(setup_fn, pattern, expected_slugs={'test-host'}):
            with tempfile.TemporaryDirectory() as tmp:
                p = Path(tmp)
                setup_fn(p)
                with self.assertRaisesRegex(ValueError, pattern):
                    rules.decide(DEV.parent, p, expected_slugs=expected_slugs)

        good = render_run()
        check_ok(good)
        check_fail(lambda p: None, 'empty')
        check_fail(lambda p: ((p / 'test-host.txt').write_text(good), (p / 'junk.bak').write_text('x')), 'unexpected file')
        check_fail(lambda p: (p / 'test-host.deadbeef.txt').write_text(good), 'versioned/extra')
        check_fail(lambda p: ((p / 'test-host.txt').write_text(good), (p / 'test-host.txt.gz').write_bytes(objective.gzip.compress(good.encode()))), 'duplicate')
        check_fail(lambda p: (p / 'test-host.txt').write_text(good), 'missing fleet file', expected_slugs={'test-host', 'new-host'})
        check_fail(lambda p: ((p / 'test-host.txt').write_text(good), (p / 'extra-host.txt').write_text(good)), 'extra host', expected_slugs={'test-host'})
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(drop_meta=('l1d_kb',))), 'missing required')
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(drop_val=True)), 'missing validation')
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(bad_val=True)), 'failed validation')
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(extra_slots=('obsolete_slot',))), 'extra/obsolete slot')
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(drop_slots=('chr.23',))), 'missing new slot')
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(extra_cand=('memcpy', 'memcpy_old'))), 'extra/obsolete candidate')
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(drop_cand=('memcpy', 'memcpy_avx2'))), 'missing new candidate')
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(drop_cand=('copy_ob.23', 'copy_ob_nt_avx2'))), 'missing new candidate')
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(drop_cand=('copy_no.23', 'copy_no_ntb_avx2'))), 'missing new candidate')
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(drop_t_cand=('copy_no.12', 'copy_no_rep_sse2'))), 'disconnected/incomplete T pairs')
        check_fail(lambda p: (p / 'test-host.txt').write_text(render_run(bad_skip='cmp.15')), 'required slot\\(s\\) skipped')

    def test_two_stage_dp_and_mode_isa_orthogonality(self):
        # 1. Canonical ISA prior must never downgrade AVX2 -> SSE2 or EVEX -> AVX2 on noise (LCB == 0).
        hosts = {
            'bdw1': {'bits': frozenset({'SSE42', 'AVX2', 'ERMS'}), 'l1_log2': 15, 'l2_log2': 18, 'l3_log2': 25, 'l3_share_log2': 20},
            'bdw2': {'bits': frozenset({'SSE42', 'AVX2', 'ERMS'}), 'l1_log2': 15, 'l2_log2': 18, 'l3_log2': 25, 'l3_share_log2': 20},
            'skx': {'bits': frozenset({'SSE42', 'AVX2', 'AVX512', 'ERMS'}), 'l1_log2': 15, 'l2_log2': 20, 'l3_log2': 25, 'l3_share_log2': 20},
            'zen4': {'bits': frozenset({'SSE42', 'AVX2', 'AVX512', 'ZMM', 'ERMS', 'FSRM', 'AMD'}), 'l1_log2': 16, 'l2_log2': 19, 'l3_log2': 24, 'l3_share_log2': 21},
        }
        cands = ['memcpy_sse2', 'memcpy_avx2', 'memcpy_evex', 'memcpy_evex512']
        needs = {
            'memcpy_sse2': frozenset(),
            'memcpy_avx2': frozenset({'SSE42', 'AVX2'}),
            'memcpy_evex': frozenset({'SSE42', 'AVX2', 'AVX512'}),
            'memcpy_evex512': frozenset({'SSE42', 'AVX2', 'AVX512', 'ZMM'}),
        }
        noisy_samples = [
            ('bdw1', None, 1.0, {'memcpy_sse2': (0.0, 0.005, 0.0), 'memcpy_avx2': (0.003, 0.005, 0.0)}),
            ('bdw2', None, 1.0, {'memcpy_sse2': (0.0, 0.005, 0.0), 'memcpy_avx2': (0.002, 0.005, 0.0)}),
            ('skx', None, 1.0, {'memcpy_avx2': (0.0, 0.005, 0.0), 'memcpy_evex': (0.004, 0.005, 0.0), 'memcpy_sse2': (0.005, 0.005, 0.0)}),
            ('zen4', None, 1.0, {'memcpy_avx2': (0.0, 0.005, 0.0), 'memcpy_evex': (0.002, 0.005, 0.0), 'memcpy_evex512': (0.003, 0.005, 0.0), 'memcpy_sse2': (0.004, 0.005, 0.0)}),
        ]
        stree = rules.fit_scalar_tree(noisy_samples, hosts, cands, needs)
        self.assertEqual(stree.predict(hosts['bdw1']), 'memcpy_avx2')
        self.assertEqual(stree.predict(hosts['skx']), 'memcpy_evex')
        self.assertEqual(stree.predict(hosts['zen4']), 'memcpy_evex512')

        # 2. Stage-1 DP smoother must remove a 1-bucket high-SE VM spike while preserving real regimes.
        tier_choice = {
            ('loop', 'evex512'): 'fill_loop_evex512',
            ('rep', 'evex512'): 'fill_rep',
            ('nt', 'evex512'): 'fill_nt_evex512',
        }
        wls_m = {}
        for k in range(9, 24):
            if k == 13:
                # 1-bucket VM noise spike favoring rep
                wls_m['fill.%d' % k] = {
                    'fill_loop_evex512': (0.14, 0.035, 0.07),
                    'fill_rep': (0.0, 0.035, 0.0),
                    'fill_nt_evex512': (1.40, 0.02, 1.36),
                }
            else:
                wls_m['fill.%d' % k] = {
                    'fill_loop_evex512': (0.0, 0.008, 0.0),
                    'fill_rep': (0.02, 0.012, 0.0),
                    'fill_nt_evex512': (1.40, 0.02, 1.36),
                }
        segs, smoothed = rules.smooth_family_dp('fill', list(range(9, 24)), hosts['zen4'], wls_m, ['loop', 'rep', 'nt'], tier_choice)
        self.assertEqual(segs, [(9, 23, 'loop')])
        self.assertEqual(smoothed[13]['loop'][0], 0.0)

        # 2b. Stage-1 DP must preserve a genuine 2-bucket NT tail (e.g. -9% ± 2.5% on k=22..23).
        wls_tail = {}
        for k in range(9, 24):
            if k < 18:
                wls_tail['fill.%d' % k] = {
                    'fill_loop_evex512': (0.0, 0.02, 0.0),
                    'fill_rep': (0.25, 0.03, 0.19),
                    'fill_nt_evex512': (1.50, 0.03, 1.44),
                }
            elif k < 22:
                wls_tail['fill.%d' % k] = {
                    'fill_loop_evex512': (0.35, 0.04, 0.27),
                    'fill_rep': (0.0, 0.01, 0.0),
                    'fill_nt_evex512': (0.25 if k < 21 else 0.01, 0.02, 0.0),
                }
            else:
                wls_tail['fill.%d' % k] = {
                    'fill_loop_evex512': (0.38, 0.04, 0.30),
                    'fill_rep': (0.09, 0.025, 0.04),
                    'fill_nt_evex512': (0.0, 0.01, 0.0),
                }
        segs_t, _ = rules.smooth_family_dp('fill', list(range(9, 24)), hosts['zen4'], wls_tail, ['loop', 'rep', 'nt'], tier_choice)
        self.assertEqual(segs_t, [(9, 17, 'loop'), (18, 21, 'rep'), (22, 23, 'nt')])

        # 2c. Smoother must not erase multi-bucket regimes below DP_SEG_PEN or reward high-SE slower modes.
        wls_sub = {}
        for k in range(9, 24):
            if k < 21:
                wls_sub['fill.%d' % k] = {
                    'fill_loop_evex512': (0.0, 0.01, 0.0),
                    'fill_rep': (0.0 if k >= 17 else 0.20, 0.01, 0.0),
                    'fill_nt_evex512': (0.50, 0.02, 0.46),
                }
            else:
                # nt consistently beats rep by 2..5% across k=21..23 (below single-host DP_SEG_PEN).
                wls_sub['fill.%d' % k] = {
                    'fill_loop_evex512': (0.20, 0.02, 0.16),
                    'fill_rep': (0.015 + 0.018 * (k - 21), 0.012, 0.0),
                    'fill_nt_evex512': (0.0, 0.008, 0.0),
                }
        _, sm_sub = rules.smooth_family_dp('fill', list(range(9, 24)), hosts['zen4'], wls_sub, ['loop', 'rep', 'nt'], tier_choice)
        self.assertGreater(sm_sub[23]['rep'][0], 0.0)
        self.assertEqual(sm_sub[23]['nt'][0], 0.0)
        # Slower noisy mode (+17% +/- 6%) must never earn lower LCB regret than cleaner faster mode (+13% +/- 3%).
        wls_noise = {
            'fill.%d' % k: {
                'fill_loop_evex512': (0.0, 0.04, 0.0),
                'fill_nt_evex512': (0.13, 0.03, 0.07),
                'fill_rep': (0.17, 0.06, 0.05),
            }
            for k in range(9, 24)
        }
        _, sm_noise = rules.smooth_family_dp('fill', list(range(9, 24)), hosts['zen4'], wls_noise, ['loop', 'rep', 'nt'], tier_choice)
        self.assertLess(sm_noise[22]['nt'][0], sm_noise[22]['rep'][0])

        # 3. Stage-2 mode tree must NEVER split on ISA bits (AVX512 cannot merge Intel SKX with AMD Zen4).
        mode_samples = []
        for m, win in (('bdw1', 'rep'), ('bdw2', 'rep'), ('skx', 'rep'), ('zen4', 'loop')):
            for k in range(11, 20):
                row = {'loop': (0.0, 0.0, 0.005), 'rep': (0.20, 0.20, 0.005)} if win == 'loop' else {'rep': (0.0, 0.0, 0.005), 'loop': (0.20, 0.20, 0.005)}
                mode_samples.append((m, k, row))
        mtree = rules.fit_mode_tree('copy_no', mode_samples, hosts, ['loop', 'rep'], lam=0.065)
        self.assertEqual(mtree.predict(hosts['skx'], 15), 'rep')
        self.assertEqual(mtree.predict(hosts['zen4'], 15), 'loop')
        self.assertEqual(mtree.predict(hosts['bdw1'], 15), 'rep')
        # Verify no ISA bit appears anywhere in the mode tree.
        def collect_preds(n):
            return [] if n.choice is not None else [n.pred] + collect_preds(n.yes) + collect_preds(n.no)
        for p in collect_preds(mtree):
            self.assertFalse(p[0] == 'bit' and p[1] in ('SSE42', 'AVX2', 'AVX512', 'ZMM'), f'illegal ISA split in mode tree: {p}')


if __name__ == '__main__':
    unittest.main()
