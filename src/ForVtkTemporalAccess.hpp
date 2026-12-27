// Internal to the bridge: the particle filters and their ForVtkTemporalSource.
#pragma once
class vtkAlgorithm;

// False if the source is not a ForVtkTemporalSource, or if it dropped the first
// time step already.
bool ForVtkConnectFilter(vtkAlgorithm* source, vtkAlgorithm* filter);
bool ForVtkUpdateFilter(vtkAlgorithm* source, vtkAlgorithm* filter, double time);
// True if the filter used time steps that it cannot get again.
bool ForVtkCannotRestart(vtkAlgorithm* source, vtkAlgorithm* filter);
