# Script para corregir los errores restantes en los tests
# Este script debe ejecutarse manualmente para cada archivo

Write-Host "=== Script de Corrección de Tests ===" -ForegroundColor Cyan
Write-Host ""

$testsToFix = @(
    @{
        File = "DepartmentControllerTest.java"
        Method = "saveOrUpdateDepartmentWithNullDto"
        Service = "departmentService.saveOrUpdateDepartment"
    },
    @{
        File = "RoleControllerTest.java"
        Method = "saveOrUpdateRoleSecurablesWithNullDto"
        Service = "roleService.saveOrUpdateRoleSecurables"
    },
    @{
        File = "ContractHireLocationControllerTest.java"
        Method1 = "getContractHireLocationsListReturnsNull"
        Method2 = "saveOrUpdateContractHireLocationWithNullDto"
        Service1 = "contractHireLocationService.getContractHireLocationsList"
        Service2 = "contractHireLocationService.saveOrUpdateContractHireLocation"
    },
    @{
        File = "ContractWorkLocationControllerTest.java"
        Method1 = "getContractWorkLocationListReturnsNull"
        Method2 = "saveOrUpdateClientBenefitGroupWithNullDto"
        Service1 = "contractWorkLocationService.getContractWorkLocationList"
        Service2 = "contractWorkLocationService.saveOrUpdateContractWorkLocation"
    },
    @{
        File = "DiskFormatControllerTest.java"
        Method1 = "getDiskFormatComboListReturnsNull"
        Method2 = "saveOrUpdateDiskFormatWithNullDto"
        Service1 = "diskFormatService.getDiskFormatComboList"
        Service2 = "diskFormatService.saveOrUpdateDiskFormat"
    },
    @{
        File = "OverheadTypeControllerTest.java"
        Methods = @("getOverheadTypeListReturnsNull", "getOverheadTypeComboListReturnsNull", "saveOrUpdateOverheadTypeWithNullDto")
    },
    @{
        File = "ProductLineControllerTest.java"
        Methods = @("getProductLineComboListReturnsNull", "saveOrUpdateProductLineWithNullDto")
    },
    @{
        File = "SalespersonControllerTest.java"
        Methods = @("getSalespersonListReturnsNull", "saveOrUpdateSalespersonWithNullDto")
    },
    @{
        File = "StateMinCallControllerTest.java"
        Method = "getStateMinCallListReturnsNull"
    },
    @{
        File = "HolidayDefinitionControllerTest.java"
        Methods = @("getAllHolidayListReturnsNull", "getHolidayDefinitionComboListReturnsNull", "saveOrUpdateHolidayDefinitionWithNullDto")
    },
    @{
        File = "SystemPrinterControllerTest.java"
        Methods = @("getAllSystemPrintersListReturnsNull", "saveOrUpateSystemPrintersWithNullDto")
    },
    @{
        File = "TrackingKeySetControllerTest.java"
        Method = "getTrackingKeySetComboListReturnsNull"
    },
    @{
        File = "FringeControllerTest.java"
        Methods = @("getTimecardFringeListReturnsNull", "saveOrUpdateFringesWithNullList")
    },
    @{
        File = "MinimumCallSetupControllerTest.java"
        Methods = @("getMinimumCallSetupListReturnsNull", "saveOrUpdateMinimumCallSetupWithNullDto", "deleteMinCallSetupWithNullList")
    }
)

Write-Host "Archivos que necesitan corrección:" -ForegroundColor Yellow
foreach ($test in $testsToFix) {
    Write-Host "  - $($test.File)" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "Correcciones necesarias:" -ForegroundColor Yellow
Write-Host "1. Para métodos 'ReturnsNull': cambiar assertNotNull() a assertNull()" -ForegroundColor White
Write-Host "2. Para métodos 'WithNullDto': agregar when().thenThrow(NullPointerException)" -ForegroundColor White
Write-Host ""
Write-Host "Total: $($testsToFix.Count) archivos" -ForegroundColor Green

