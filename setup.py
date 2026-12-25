from setuptools import setup
from Cython.Build import cythonize

setup(
    ext_modules=cythonize(
        ["engine.pyx", "run.pyx"],
        language_level=3,
    ),
)