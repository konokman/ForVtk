#include <vtkCompositeDataDisplayAttributes.h>
#include <vtkCompositeDataIterator.h>
#include <vtkCompositeDataSet.h>
#include <vtkCompositePolyDataMapper.h>
#include <vtkNew.h>
#include <vtkPolyData.h>
#include <vtkSmartPointer.h>

#ifdef _WIN32
#define FV_API __declspec(dllexport)
#else
#define FV_API
#endif

namespace {
// The mapper can also be a plain vtkPolyDataMapper that an actor returned.
vtkCompositePolyDataMapper* self(void* p) {
    return vtkCompositePolyDataMapper::SafeDownCast(static_cast<vtkObjectBase*>(p));
}
// VTK reads a null pointer here if the mapper has no input.
vtkCompositePolyDataMapper* with_block(void* p, int index) {
    auto* mapper = self(p);
    if (!mapper || index < 0) return nullptr;
    auto* input = mapper->GetInputDataObject(0, 0);
    if (!input) return nullptr;
    return vtkCompositeDataDisplayAttributes::DataObjectFromIndex(static_cast<unsigned int>(index), input) ? mapper : nullptr;
}
}

extern "C" {
FV_API void* vtkCompositePolyDataMapper_New() {
    auto* mapper = vtkCompositePolyDataMapper::New();
    vtkNew<vtkCompositeDataDisplayAttributes> attributes;
    mapper->SetCompositeDataDisplayAttributes(attributes);
    return mapper;
}
// VTK draws surfaces only and can read a null pointer for a block of another type.
FV_API int vtkCompositePolyDataMapper_SetInputDataObject(void* p, void* data) {
    auto* mapper = self(p);
    auto* input = vtkCompositeDataSet::SafeDownCast(static_cast<vtkObjectBase*>(data));
    if (!mapper || !input) return 0;
    vtkSmartPointer<vtkCompositeDataIterator> block;
    block.TakeReference(input->NewIterator());
    for (block->InitTraversal(); !block->IsDoneWithTraversal(); block->GoToNextItem()) {
        if (vtkPolyData::SafeDownCast(block->GetCurrentDataObject())) continue;
        vtkErrorWithObjectMacro(mapper, << "Block " << block->GetCurrentFlatIndex() << " is not a vtkPolyData.");
        return 0;
    }
    mapper->SetInputDataObject(input);
    return 1;
}
FV_API int vtkCompositePolyDataMapper_SetBlockVisibility(void* p, int index, int value) {
    auto* mapper = with_block(p, index);
    if (mapper) mapper->SetBlockVisibility(static_cast<unsigned int>(index), value != 0);
    return mapper ? 1 : 0;
}
FV_API int vtkCompositePolyDataMapper_GetBlockVisibility(void* p, int index) {
    auto* mapper = with_block(p, index);
    return !mapper || mapper->GetBlockVisibility(static_cast<unsigned int>(index)) ? 1 : 0;
}
FV_API void vtkCompositePolyDataMapper_RemoveBlockVisibility(void* p, int index) {
    if (auto* mapper = with_block(p, index)) mapper->RemoveBlockVisibility(static_cast<unsigned int>(index));
}
FV_API void vtkCompositePolyDataMapper_RemoveBlockVisibilities(void* p) {
    if (auto* mapper = self(p)) mapper->RemoveBlockVisibilities();
}
FV_API int vtkCompositePolyDataMapper_SetBlockColor(void* p, int index, double r, double g, double b) {
    auto* mapper = with_block(p, index);
    if (mapper) mapper->SetBlockColor(static_cast<unsigned int>(index), r, g, b);
    return mapper ? 1 : 0;
}
// VTK leaves the values as they are if the block has no color.
FV_API void vtkCompositePolyDataMapper_GetBlockColor(void* p, int index, double* color) {
    color[0] = color[1] = color[2] = 1;
    if (auto* mapper = with_block(p, index)) mapper->GetBlockColor(static_cast<unsigned int>(index), color);
}
FV_API void vtkCompositePolyDataMapper_RemoveBlockColor(void* p, int index) {
    if (auto* mapper = with_block(p, index)) mapper->RemoveBlockColor(static_cast<unsigned int>(index));
}
FV_API void vtkCompositePolyDataMapper_RemoveBlockColors(void* p) {
    if (auto* mapper = self(p)) mapper->RemoveBlockColors();
}
FV_API int vtkCompositePolyDataMapper_SetBlockOpacity(void* p, int index, double value) {
    auto* mapper = with_block(p, index);
    if (mapper) mapper->SetBlockOpacity(static_cast<unsigned int>(index), value);
    return mapper ? 1 : 0;
}
FV_API double vtkCompositePolyDataMapper_GetBlockOpacity(void* p, int index) {
    auto* mapper = with_block(p, index);
    return mapper ? mapper->GetBlockOpacity(static_cast<unsigned int>(index)) : 0;
}
FV_API void vtkCompositePolyDataMapper_RemoveBlockOpacity(void* p, int index) {
    if (auto* mapper = with_block(p, index)) mapper->RemoveBlockOpacity(static_cast<unsigned int>(index));
}
FV_API void vtkCompositePolyDataMapper_RemoveBlockOpacities(void* p) {
    if (auto* mapper = self(p)) mapper->RemoveBlockOpacities();
}
FV_API void vtkCompositePolyDataMapper_SetColorMissingArraysWithNanColor(void* p, int value) {
    if (auto* mapper = self(p)) mapper->SetColorMissingArraysWithNanColor(value != 0);
}
FV_API int vtkCompositePolyDataMapper_GetColorMissingArraysWithNanColor(void* p) {
    auto* mapper = self(p);
    return mapper && mapper->GetColorMissingArraysWithNanColor() ? 1 : 0;
}
}
