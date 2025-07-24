using Revise
using EnerginetData

_api = EnerginetData.EnerginetAPI()
d = EnerginetData.get_datasets(_api, include_discontinued=false)
nothing
