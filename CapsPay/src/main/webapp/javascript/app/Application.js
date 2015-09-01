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
              'CapsPay.util.MultiCheckBoxCombo',
              'CapsPay.util.CheckCombo',
              /*Common views*/
              'CapsPay.view.common.CustomNumberField',
              'CapsPay.view.common.CustomForm',
              'CapsPay.view.common.CustomGrid',
              'CapsPay.view.common.CustomCombo',
              'CapsPay.view.common.CustomTextField',
              'CapsPay.view.common.CustomTextArea',
              /*Header view*/
              'CapsPay.view.header.Header',
              /*EOR detail view*/
              'CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceDetail',
              'CapsPay.view.adminview.eor.glaccount.GLAccountDetail',
              'CapsPay.view.adminview.eor.eorsui.EorSuiDetail',
              'CapsPay.view.adminview.eor.billingsui.BillingSuiDetail',
              'CapsPay.view.adminview.eor.bankaccount.BankAccountDetail',
              'CapsPay.view.adminview.eor.taxpayments.TaxPaymentDetail',
              /*Client*/
              'CapsPay.view.adminview.client.clients.ClientDetail',
              'CapsPay.view.adminview.client.clientcoordinators.ClientCoordinatorDetail',
              'CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumberDetail',
              'CapsPay.view.adminview.client.clientsalesperson.ClientSalespersonDetail',
              'CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupDetail',
              'CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiDetail',
              'CapsPay.view.adminview.client.clientcontracts.ClientContractDetail',
              'CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeDetail',
              'CapsPay.view.adminview.client.clientotherpaycostcodes.ClientOtherPayCostCodeDetail',
              'CapsPay.view.adminview.client.clientgrosscostcodes.ClientGrossCostCodeDetail',
              'CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingDetail',
              'CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateDetail',
              'CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplierDetail',
              'CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetail',
              'CapsPay.view.adminview.client.clientfees.ClientFeeDetail',
              
              /*Main App - Client*/
              'CapsPay.view.mainview.client.clients.Client',
              'CapsPay.view.mainview.client.clientemployees.ClientEmployees',
              'CapsPay.view.mainview.client.accruedfringes.AccruedFringes',
              'CapsPay.view.mainview.client.projects.Projects',
              'CapsPay.view.mainview.client.truckloadingdates.TruckLoadingDate',
              'CapsPay.view.mainview.client.clientgrosscostcodes.ClientGrossCostCode',
              'CapsPay.view.mainview.client.clientbillingcontact.ClientBillingContact',
              'CapsPay.view.mainview.client.clientexpensecostcodes.ClientExpenseCostCode',
              'CapsPay.view.mainview.client.clientotherpaycostcodes.ClientOtherPayCostCode',
              /*Batch*/
              'CapsPay.view.mainview.batch.timecards.Timecard',
              'CapsPay.view.mainview.batch.batchfees.BatchFees',
              'CapsPay.view.mainview.batch.batchdeductions.BatchDeduction',
              'CapsPay.view.mainview.batch.unclaimedtimecards.UnclaimedTimecardsWin',
              'CapsPay.view.mainview.batch.batchexpensecostcodes.BatchExpenseCostCode',
              'CapsPay.view.mainview.batch.batchgrosscostcodes.BatchGrossCostCode',
              'CapsPay.view.mainview.batch.batchotherpaycostcodes.BatchOtherPayCostCode',
              /*OT rules view*/
              'CapsPay.view.adminview.rules.otrules.OTRules',
              'CapsPay.view.adminview.rules.otlongdayrule.OTLongDayRule',
              'CapsPay.view.adminview.rules.otruleassignment.OTRuleAssignment',
              /* MP rules view*/
              'CapsPay.view.adminview.rules.mprules.MPRules',
              'CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignment',
              /*Consec Day Rule view*/
              'CapsPay.view.adminview.rules.consecdayrules.ConsecDayRules',
              'CapsPay.view.adminview.rules.consecdaypayband.ConsecDayPayBand',
              'CapsPay.view.adminview.rules.consecdayruleassignment.ConsecDayRuleAssignment',
              /*Rest Violation Rule view*/
              'CapsPay.view.adminview.rules.restviolationrules.RestViolationRules',
              'CapsPay.view.adminview.rules.restviolationruleassignment.RestViolationRuleAssignment',
              /* Night Premium rules view*/
              'CapsPay.view.adminview.rules.nightpremium.NightPremium',
              'CapsPay.view.adminview.rules.nightpremiumdetail.NightPremiumDetail',
              'CapsPay.view.adminview.rules.nightpremiumassignment.NightPremiumAssignment',
              /*Fringe RUles view*/
              'CapsPay.view.adminview.rules.fringetype.FringeType',
              'CapsPay.view.adminview.rules.fringerule.FringeRule',
              'CapsPay.view.adminview.rules.fringerulelines.FringeRuleLines',
              'CapsPay.view.adminview.rules.fringeruleassignment.FringeRuleAssignment',
              /*Change Of Day view*/
              'CapsPay.view.adminview.rules.changeofday.ChangeOfDay',
              'CapsPay.view.adminview.rules.changeofdayassignment.ChangeOfDayAssignment',
              /*Prod Fee view*/
              'CapsPay.view.adminview.rules.prodfeeassignment.ProdFeeAssignment',
              /*Sick Time Rules view*/
              'CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRules',
              /*System views*/
              'CapsPay.view.adminview.system.lookuptbl.LookUpTblDetail',
              'CapsPay.view.adminview.system.hirelocation.HireLocationDetail',
              'CapsPay.view.adminview.system.location.LocationDetail',
              'CapsPay.view.adminview.system.expdefinitions.ExpDefinitionDetail',
              'CapsPay.view.adminview.system.stateminwages.StateMinWageDetail',
              'CapsPay.view.adminview.system.trackingkeysets.TrackingKeySetDetail',
              'CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefDetail',
              'CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxDetail',
              'CapsPay.view.adminview.system.nonsymmetrytaxloc.NonSymTaxLocDetail',
              'CapsPay.view.adminview.system.holidaydefinitions.HolidayDefinitionDetail',
              'CapsPay.view.adminview.system.wctypes.WcTypeDetail',
              'CapsPay.view.adminview.system.wcmapping.WcMappingDetail',
              'CapsPay.view.adminview.system.workzones.WorkZoneDetail',
              'CapsPay.view.adminview.system.workstatus.WorkStatusDetail',
              'CapsPay.view.adminview.system.paytypemapping.PayTypeMappingDetail',
              'CapsPay.view.adminview.system.systemprinters.SystemPrinterDetail',
              /* Setup views*/
              'CapsPay.view.adminview.setup.contracts.ContractsDetail',
              'CapsPay.view.adminview.setup.offices.OfficeDetail',
              'CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationDetail',
              'CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocationDetail',
              'CapsPay.view.adminview.setup.unions.UnionDetail',
              'CapsPay.view.adminview.setup.contractunions.ContractUnionDetail',
              'CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionDetail',
              'CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitDetail',
              'CapsPay.view.adminview.setup.contractunionschedules.ContractUnionScheduleDetail',
              'CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationDetail',
              'CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleDetail',
              'CapsPay.view.adminview.setup.unionholidays.UnionHolidayDetail',
              'CapsPay.view.adminview.setup.holidaydates.HolidayDateDetail',
              'CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolDetail',
              'CapsPay.view.adminview.setup.productline.ProductLineDetail',
              'CapsPay.view.adminview.setup.diskformat.DiskFormatDetail',
              'CapsPay.view.adminview.setup.costgroup.CostGroupDetail',
              'CapsPay.view.adminview.setup.wcgroup.WcGroupDetail',
              'CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetails',
              'CapsPay.view.adminview.setup.wccode.WcCodeDetail',
              'CapsPay.view.adminview.setup.deductionlimits.DeductionLimitDetail',
              'CapsPay.view.adminview.setup.categorytype.CategoryTypeDetail',
              'CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionDetail',
              'CapsPay.view.adminview.setup.overheadtype.OverHeadTypeDetail',
              'CapsPay.view.adminview.setup.benefitgroup.BenefitGroupDetail',
              'CapsPay.view.adminview.setup.paymenttype.PaymentTypeDetail',
              'CapsPay.view.adminview.setup.deductiontypes.DeductionTypeDetail',
              'CapsPay.view.adminview.setup.feetype.FeeTypeDetail',
              'CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpDetail',
              'CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetails',
              'CapsPay.view.adminview.setup.signatorymaintenance.SignatoryMaintenanceDetail',
              'CapsPay.view.adminview.setup.salesperson.SalespersonDetail',
              /*Reports views*/
              'CapsPay.view.adminview.reports.reportgroup.ReportGroup',
              'CapsPay.view.adminview.reports.reportgroupdetail.ReportGroupDetail',
              'CapsPay.view.mainview.reports.reportmanager.ReportManager',
              'CapsPay.view.mainview.reports.submitreports.SubmitReport',
              /* Security Views*/
              'CapsPay.view.adminview.security.roles.RoleDetail',
              'CapsPay.view.adminview.security.users.UserDetail',
              
              /*Main App*/
              
              /*Project*/
              'CapsPay.view.mainview.project.projectemployees.ProjectEmployees',
              'CapsPay.view.mainview.project.projectlocations.ProjectLocations',
              'CapsPay.view.mainview.project.batches.Batches',
              'CapsPay.view.mainview.project.projectaccrued.ProjectAccrued',
              'CapsPay.view.mainview.project.reportgroupdetail.ReportGroupDetail',
              'CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroup',
              'CapsPay.view.mainview.project.projectbatchfees.ProjectBatchFees',
              'CapsPay.view.mainview.project.projectcontract.ProjectContract',
              /*Inquiry*/
              'CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCount',
              'CapsPay.view.mainview.inquiry.employee.Employee',
              'CapsPay.view.mainview.inquiry.batch.Batch',
              'CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheck',
              'CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePayments',
              'CapsPay.view.mainview.inquiry.employeeworkedbystate.EmployeeWorkedByState',
              'CapsPay.view.mainview.inquiry.payrollhistory.PayrollHistory',
              /*EOR*/
              'CapsPay.view.mainview.eor.eoremployee.EorEmployee',
              'CapsPay.view.mainview.eor.consolidate.Consolidate',
              'CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAudit',
              'CapsPay.view.mainview.eor.invoicing.Invoice',
              'CapsPay.view.mainview.eor.voidadjustments.VoidAdjustments',
              'CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenance'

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
