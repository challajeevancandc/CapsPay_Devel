/**
 * The main application class. An instance of this class is created by app.js when it calls
 * Ext.application(). This is the ideal place to handle application launch and initialization
 * details.
 */

Ext.define('CapsPay.Application', {
    extend: 'Ext.app.Application',
    name: 'CapsPay',
    appFolder:'javascript/app',
    
//    autoCreateViewport: 'CapsPay.view.main.Main',
    
    views:[
           'CapsPay.view.login.Login',
           'CapsPay.view.main.Main'
           ],
    
    requires:[
              /* Util Classes*/
              'CapsPay.util.Helper',
              'CapsPay.util.Searching',
              'CapsPay.util.Overrides',
              'CapsPay.util.TabCloseMenu',
              'CapsPay.util.Validation',
              'CapsPay.util.InputTextMask',
              /*Common views*/
              'CapsPay.view.common.CustomNumberField',
              'CapsPay.view.common.CustomComboGrid',
              'CapsPay.view.common.CustomForm',
              'CapsPay.view.common.CustomGrid',
              'CapsPay.view.common.CustomCombo',
              'CapsPay.view.common.CustomTextField',
              'CapsPay.view.common.CustomTextArea',
              /*EOR detail view*/
              'CapsPay.view.eor.eormaintenance.EorMaintenanceDetail',
              'CapsPay.view.eor.glaccount.GLAccountDetail',
              'CapsPay.view.eor.eorsui.EorSuiDetail',
              'CapsPay.view.eor.billingsui.BillingSuiDetail',
              'CapsPay.view.eor.bankaccount.BankAccountDetail',
              'CapsPay.view.eor.taxpayments.TaxPaymentDetail',
              /*Client*/
              'CapsPay.view.client.clients.ClientDetail',
              'CapsPay.view.client.clientcoordinators.ClientCoordinatorDetail',
              'CapsPay.view.client.clientprodjobnumber.ClientProdJobNumberDetail',
              'CapsPay.view.client.clientsalesperson.ClientSalespersonDetail',
              'CapsPay.view.client.clientbenefitgroup.ClientBenefitGroupDetail',
              'CapsPay.view.client.clientbillingsui.ClientBillingSuiDetail',
              'CapsPay.view.client.clientcontracts.ClientContractDetail',
              'CapsPay.view.client.clientexpensecostcodes.ClientExpenseCostCodeDetail',
              'CapsPay.view.client.clientotherpaycostcodes.ClientOtherPayCostCodeDetail',
              'CapsPay.view.client.clientgrosscostcodes.ClientGrossCostCodeDetail',
              'CapsPay.view.client.clientfringemapping.ClientFringeMappingDetail',
              'CapsPay.view.client.clienttruckloadingdates.ClientTruckLoadingDateDetail',
              'CapsPay.view.client.clientotpremiummultipliers.ClientOtPremiumMultiplierDetail',
              'CapsPay.view.client.clientbillingcontact.ClientBillingContactDetail',
              'CapsPay.view.client.clientfees.ClientFeeDetail',
              'CapsPay.view.client.accruedfringes.AccruedFringes',
              /*Batch*/
              'CapsPay.view.batch.timecards.Timecard',
              'CapsPay.view.batch.batchfees.BatchFees',
              'CapsPay.view.batch.batchdeductions.BatchDeduction',
              'CapsPay.view.batch.unclaimedtimecards.UnclaimedTimecardsWin',
              /*OT rules view*/
              'CapsPay.view.rules.otrules.OTRules',
              'CapsPay.view.rules.otlongdayrule.OTLongDayRule',
              'CapsPay.view.rules.otruleassignment.OTRuleAssignment',
              /* MP rules view*/
              'CapsPay.view.rules.mprules.MPRules',
              'CapsPay.view.rules.mpruleassignment.MPRuleAssignment',
              /*Consec Day Rule view*/
              'CapsPay.view.rules.consecdayrules.ConsecDayRules',
              'CapsPay.view.rules.consecdaypayband.ConsecDayPayBand',
              'CapsPay.view.rules.consecdayruleassignment.ConsecDayRuleAssignment',
              /*Rest Violation Rule view*/
              'CapsPay.view.rules.restviolationrules.RestViolationRules',
              'CapsPay.view.rules.restviolationruleassignment.RestViolationRuleAssignment',
              /* Night Premium rules view*/
              'CapsPay.view.rules.nightpremium.NightPremium',
              'CapsPay.view.rules.nightpremiumdetail.NightPremiumDetail',
              'CapsPay.view.rules.nightpremiumassignment.NightPremiumAssignment',
              /*Fringe RUles view*/
              'CapsPay.view.rules.fringetype.FringeType',
              'CapsPay.view.rules.fringerule.FringeRule',
              'CapsPay.view.rules.fringerulelines.FringeRuleLines',
              'CapsPay.view.rules.fringeruleassignment.FringeRuleAssignment',
              /*Change Of Day view*/
              'CapsPay.view.rules.changeofday.ChangeOfDay',
              'CapsPay.view.rules.changeofdayassignment.ChangeOfDayAssignment',
              /*Prod Fee view*/
              'CapsPay.view.rules.prodfeeassignment.ProdFeeAssignment',
              /*Sick Time Rules view*/
              'CapsPay.view.rules.sicktimeaccrualrules.SickTimeAccrualRules',
              /*System views*/
              'CapsPay.view.system.lookuptbl.LookUpTblDetail',
              'CapsPay.view.system.hirelocation.HireLocationDetail',
              'CapsPay.view.system.location.LocationDetail',
              'CapsPay.view.system.expdefinitions.ExpDefinitionDetail',
              'CapsPay.view.system.stateminwages.StateMinWageDetail',
              'CapsPay.view.system.trackingkeysets.TrackingKeySetDetail',
              'CapsPay.view.system.otherpaydefinition.OtherPayDefDetail',
              'CapsPay.view.system.nonsymmetrytax.NonSymTaxDetail',
              'CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetail',
              'CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetail',
              'CapsPay.view.system.wctypes.WcTypeDetail',
              'CapsPay.view.system.wcmapping.WcMappingDetail',
              'CapsPay.view.system.workzones.WorkZoneDetail',
              'CapsPay.view.system.workstatus.WorkStatusDetail',
              'CapsPay.view.system.paytypemapping.PayTypeMappingDetail',
              'CapsPay.view.system.systemprinters.SystemPrinterDetail',
              /* Setup views*/
              'CapsPay.view.setup.contracts.ContractsDetail',
              'CapsPay.view.setup.offices.OfficeDetail',
              'CapsPay.view.setup.contracthirelocations.ContractHireLocationDetail',
              'CapsPay.view.setup.contractworklocations.ContractWorkLocationDetail',
              'CapsPay.view.setup.unions.UnionDetail',
              'CapsPay.view.setup.contractunions.ContractUnionDetail',
              'CapsPay.view.setup.contractuniondeductions.ContractUnionDeductionDetail',
              'CapsPay.view.setup.contractunionbenefits.ContractUnionBenefitDetail',
              'CapsPay.view.setup.contractunionschedules.ContractUnionScheduleDetail',
              'CapsPay.view.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationDetail',
              'CapsPay.view.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleDetail',
              'CapsPay.view.setup.unionholidays.UnionHolidayDetail',
              'CapsPay.view.setup.holidaydates.HolidayDateDetail',
              'CapsPay.view.setup.clientbillingpool.ClientBillingPoolDetail',
              'CapsPay.view.setup.productline.ProductLineDetail',
              'CapsPay.view.setup.diskformat.DiskFormatDetail',
              'CapsPay.view.setup.costgroup.CostGroupDetail',
              'CapsPay.view.setup.wcgroup.WcGroupDetail',
              'CapsPay.view.setup.wcgroupdetails.WcGroupDetails',
              'CapsPay.view.setup.wccode.WcCodeDetail',
              'CapsPay.view.setup.deductionlimits.DeductionLimitDetail',
              'CapsPay.view.setup.categorytype.CategoryTypeDetail',
              'CapsPay.view.setup.futacreditreduction.FutaCreditReductionDetail',
              'CapsPay.view.setup.overheadtype.OverHeadTypeDetail',
              'CapsPay.view.setup.benefitgroup.BenefitGroupDetail',
              'CapsPay.view.setup.paymenttype.PaymentTypeDetail',
              'CapsPay.view.setup.deductiontypes.DeductionTypeDetail',
              'CapsPay.view.setup.feetype.FeeTypeDetail',
              'CapsPay.view.setup.mincallsetup.MinCallSetUpDetail',
              'CapsPay.view.setup.costgroupdetails.CostGroupDetails',
              'CapsPay.view.setup.signatorymaintenance.SignatoryMaintenanceDetail',
              'CapsPay.view.setup.salesperson.SalespersonDetail',
              /*Reports views*/
              'CapsPay.view.reports.reportgroup.ReportGroup',
              'CapsPay.view.reports.reportgroupdetail.ReportGroupDetail',
              /* Security Views*/
              'CapsPay.view.security.roles.RoleDetail',
              'CapsPay.view.security.users.UserDetail',
              
              /*Main App*/
              
              /*Project*/
              'CapsPay.view.project.projectemployees.ProjectEmployees',
              'CapsPay.view.project.projectlocations.ProjectLocations',
              'CapsPay.view.project.batches.Batches',
              'CapsPay.view.project.projectaccrued.ProjectAccrued',
              'CapsPay.view.project.reportgroupdetail.ReportGroupDetail',
              'CapsPay.view.project.projectbenefitgroup.ProjectBenefitGroup',
              'CapsPay.view.project.projectbatchfees.ProjectBatchFees',
              'CapsPay.view.project.projectcontract.ProjectContract',
              /*Inquiry*/
              'CapsPay.view.inquiry.monthlywagecount.MonthlyWageCount',
              'CapsPay.view.inquiry.employee.Employee',
              'CapsPay.view.inquiry.batch.Batch',
              'CapsPay.view.inquiry.employeecheck.EmployeeCheck',
              'CapsPay.view.inquiry.duplicatepayments.DuplicatePayments',
              'CapsPay.view.inquiry.employeeworkedbystate.EmployeeWorkedByState'

              ],
    stores: [
        // TODO: add global / shared stores here
    ],
    
    launch: function () {
        // TODO - Launch the application

    	// It's important to note that this type of application could use
        // any type of storage, i.e., Cookies, LocalStorage, etc.
        var loggedIn;

        // Check to see the current value of the localStorage key
        loggedIn = sessionStorage.getItem("CapsPayLoggedIn");

        // This ternary operator determines the value of the TutorialLoggedIn key.
        // If TutorialLoggedIn isn't true, we display the login window,
        // otherwise, we display the main view
        Ext.widget(loggedIn ? 'app-main' : 'login');
    }
});
