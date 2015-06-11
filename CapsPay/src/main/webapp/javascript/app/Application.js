/**
 * The main application class. An instance of this class is created by app.js when it calls
 * Ext.application(). This is the ideal place to handle application launch and initialization
 * details.
 */
Ext.define('CapsPay.Application', {
    extend: 'Ext.app.Application',
    name: 'CapsPay',
    appFolder:'javascript/app',
    autoCreateViewport: 'CapsPay.view.main.Main',
    requires:[
              /* Util Classes*/
              'CapsPay.util.Helper',
              'CapsPay.util.Searching',
              /*common views*/
              'CapsPay.view.common.CommonNumberField',
              /*EOR detail view*/
              'CapsPay.view.eor.EmployeeDetail',
              /*Client*/
              'CapsPay.view.client.clients.ClientsDetails',
              /*OT rules view*/
              'CapsPay.view.rules.overtime.otrules.OTRulesDetail',
              'CapsPay.view.rules.overtime.longday.LongDay',
              'CapsPay.view.rules.overtime.assignment.RuleAssignment',
              /* MP rules view*/
              'CapsPay.view.rules.mealpenalty.assignment.MPAssignment',
              'CapsPay.view.rules.mealpenalty.mprules.MPRulesDetail',
              /*System views*/
              'CapsPay.view.system.lookuptbl.LookUpTblDetail',
              'CapsPay.view.system.hireloc.HireLocDetail',
              'CapsPay.view.system.location.LocationDetail',
              'CapsPay.view.system.expdefinitions.ExpDefinitionDetail',
              'CapsPay.view.system.stateminwages.StateMinWageDetail',
              'CapsPay.view.system.trakingkeysets.TrackingKeySetDetail',
              'CapsPay.view.system.otherpaydefinition.OtherPayDefDetail',
              'CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetail',
              'CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetail',
              'CapsPay.view.system.wctypes.WcTypeDetail',
              'CapsPay.view.system.paytypemapping.PayTypeMappingDetail',
              'CapsPay.view.system.systemprinters.SystemPrinterDetail',
              /* setup views*/
              'CapsPay.view.setup.contracts.ContractsDetail'
              ],
    stores: [
        // TODO: add global / shared stores here
    ],
    
    launch: function () {
        // TODO - Launch the application
    }
});
