import json

DEFAULT = {
    'phase': 'auto',
    'jcc64': False,
    'loop_align': 16,
    'kortest': 'loop',
    'zero_lca': False,
    'merge_ret': True,
    'inc_dec': True,
    'merge_ivs': True,
}


def normalize(p):
    out = dict(DEFAULT)
    if p is None:
        return out
    if isinstance(p, (int, str)):
        out['phase'] = p
        return out
    for k, v in p.items():
        if k in out:
            out[k] = v
    return out


def diff_default(p):
    n = normalize(p)
    return {k: v for k, v in n.items() if v != DEFAULT[k]}


class Profiles(dict):

    def get(self, name, default=None):
        if name in self:
            return normalize(self[name])
        config, dot, fn = name.partition('.')
        if not dot or config == 'jcc':
            return normalize(default) if default is not None else dict(DEFAULT)
        mine, best = set(config.split('_')), None
        for key in sorted(self):
            other, _, f = key.partition('.')
            theirs = set(other.split('_'))
            if f == fn and theirs <= mine and (best is None or len(theirs) > best[0]):
                best = (len(theirs), self[key])
        if best is not None:
            return normalize(best[1])
        return normalize(default) if default is not None else dict(DEFAULT)


def load_profiles(source, profiles_path=None):
    phases_path = source / 'dev/phases.json'
    profiles_path = profiles_path or source / 'dev/profiles.json'
    data = {}
    if phases_path.exists():
        data = {k: {'phase': v} for k, v in json.loads(phases_path.read_text()).items()}
    if profiles_path.exists():
        for k, v in json.loads(profiles_path.read_text()).items():
            data.setdefault(k, {}).update({'phase': v} if isinstance(v, (int, str)) else v)
    return Profiles(data)
