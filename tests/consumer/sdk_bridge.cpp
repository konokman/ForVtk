// Exercise the two legacy DLL exports through the installed import library.
extern "C" int ForVtkDemoScalars_Apply(void*);
extern "C" void* fv_ld3_make_velocity_array();
extern "C" void fv_delete(void*);

int main() {
    if (ForVtkDemoScalars_Apply(nullptr) != 0) return 1;
    void* velocity = fv_ld3_make_velocity_array();
    if (!velocity) return 2;
    fv_delete(velocity);
    return 0;
}
