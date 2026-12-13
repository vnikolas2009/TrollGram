"""Stand-ins for the Java side of exteraGram (`java.*`, `org.telegram.*`, `android.*`, ...).

Most plugins import a few Android classes at the top of the file even when the interesting
part is plain Python. The imports succeed with placeholders, so the plugin loads; using a
placeholder raises `UnsupportedOnIOS`. Subclassing one (a Java listener) is allowed.
"""

import importlib.abc
import importlib.machinery
import sys
import types

import trollgram_bridge

_ROOTS = ("java", "javax", "org", "android", "androidx", "com", "de", "dalvik", "kotlin")

imported = set()


class _JavaMeta(type):
    def __getattr__(cls, name):
        if name.startswith("__"):
            raise AttributeError(name)
        return _placeholder(cls.__qualname__ + "." + name)

    def __call__(cls, *args, **kwargs):
        trollgram_bridge.unsupported("Android class " + cls.__qualname__)


def _placeholder(name):
    return _JavaMeta(name, (), {})


def _plain_base(*args, **kwargs):
    class JavaProxy:
        def __init__(self, *args, **kwargs):
            pass

    return JavaProxy


class _JavaModule(types.ModuleType):
    def __getattr__(self, name):
        if name.startswith("__"):
            raise AttributeError(name)
        if self.__name__ == "java":
            if name == "dynamic_proxy":
                return _plain_base
            if name in ("static_proxy", "jclass", "cast", "jarray"):
                return _placeholder(name)
        imported.add(self.__name__ + "." + name)
        return _placeholder(name)


class _Finder(importlib.abc.MetaPathFinder, importlib.abc.Loader):
    def find_spec(self, fullname, path=None, target=None):
        if fullname.split(".")[0] not in _ROOTS:
            return None
        return importlib.machinery.ModuleSpec(fullname, self, is_package=True)

    def create_module(self, spec):
        return _JavaModule(spec.name)

    def exec_module(self, module):
        pass


def install():
    # Appended last: a real module of the same name always wins.
    if not any(isinstance(finder, _Finder) for finder in sys.meta_path):
        sys.meta_path.append(_Finder())
