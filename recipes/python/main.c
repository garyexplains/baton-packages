#include <Python.h>

int main(int argc, char **argv) {
    PyConfig c;
    PyConfig_InitPythonConfig(&c);
    c.write_bytecode = 0;
    c.site_import = 0;
    c.use_environment = 0;
    c.install_signal_handlers = 0;
    c.module_search_paths_set = 1;
    PyStatus status;
#define CHECK(call) do { status = (call); if (PyStatus_Exception(status)) goto error; } while (0)
    CHECK(PyConfig_SetBytesArgv(&c, argc, argv));
    CHECK(PyConfig_SetString(&c, &c.executable, L"/usr/bin/python"));
    CHECK(PyConfig_SetString(&c, &c.prefix, L"/usr"));
    CHECK(PyConfig_SetString(&c, &c.exec_prefix, L"/usr"));
    CHECK(PyWideStringList_Append(&c.module_search_paths, c.executable));
    CHECK(Py_InitializeFromConfig(&c));
    PyConfig_Clear(&c);
    return Py_RunMain();
error:
    PyConfig_Clear(&c);
    Py_ExitStatusException(status);
}
