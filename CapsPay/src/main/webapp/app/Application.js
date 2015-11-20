/**
 * The main application class. An instance of this class is created by app.js when it
 * calls Ext.application(). This is the ideal place to handle application launch and
 * initialization details.
 */

if (!String.prototype.startsWith) {
  String.prototype.startsWith = function(searchString, position) {
    position = position || 0;
    return this.indexOf(searchString, position) === position;
  };
}

// override for date field filters
Ext.override(Ext.Date,{
	 clone: function(date) {
	    	date = new Date(date);
	        return new Date(date.getTime());
	    }
});


Ext.override(Ext.form.field.ComboBox,{
	 beforeBlur: function () {
         //if (this.getRawValue().length != 0) {
        	 var r = this.findRecord(this.displayField, this.getRawValue());         
        	 if (!r.data) {
        		 this.lastSelection = [];
        		 this.setValue('');
        	    /* var index = this.store.indexOf(r);
        	     this.initSelect = true;
        	     this.fireEvent("select", this, r, index);
        	     this.initSelect = false;*/
        	 }
        /* } else {
        	 this.lastSelection = [];
         }*/
         
         this.callOverridden();
     }
});

Ext.override(Ext.data.proxy.Ajax, { timeout: 1200000 });
Ext.Ajax.setTimeout(120000);
Ext.define('CapsPay.Application', {
    extend: 'Ext.app.Application',
    
    name: 'CapsPay',

   views:[
           'CapsPay.view.login.Login',
           'CapsPay.view.main.Main'
           ],
    stores : ['CapsPay.store.ServiceCommunication'],
    requires : [
				 'CapsPay.view.login.Login',
				 'CapsPay.view.main.Main',
				/*common field used */
				'Ext.form.field.Date',
				'Ext.form.field.Checkbox',
				'Ext.form.field.Display',
				'Ext.form.FieldContainer',
				'Ext.form.field.Number' ,
				'Ext.layout.container.HBox',
				'Ext.layout.container.VBox',
				'Ext.layout.container.Anchor',
				'Ext.layout.container.Column', 
				'Ext.container.Container',
				'Ext.form.FieldSet',
				'Ext.form.field.Hidden',
				'Ext.form.field.Text',
				'Ext.form.field.ComboBox',
				'Ext.form.field.Radio',
				'Ext.form.field.File',

				'CapsPay.util.Helper',
				'CapsPay.util.InputTextMask',
				'CapsPay.view.common.CustomTextField',
				'CapsPay.util.Validation',
				'Ext.grid.filters.Filters',
				'CapsPay.util.Permission',
				//'CapsPay.util.Overrides',
				/*Common views*/
              'CapsPay.view.common.CustomNumberField',
              'CapsPay.view.common.CustomForm',
              'CapsPay.view.common.CustomGrid',
              'CapsPay.view.common.CustomCombo',
              'CapsPay.view.common.CustomTextField',
              'CapsPay.view.common.CustomTextArea',
				/*Client*/
              'CapsPay.view.adminview.client.clients.Clients',
              'CapsPay.view.adminview.client.clientcoordinators.ClientCoordinator',
              'CapsPay.view.adminview.client.clientprodjobnumber.ClientProdJobNumber',
              'CapsPay.view.adminview.client.clientsalesperson.ClientSalesperson',
              'CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroup',
              'CapsPay.view.adminview.client.clientbillingsui.ClientBillingSui',
              'CapsPay.view.adminview.client.clientcontracts.ClientContracts',
              'CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeDetail',
              'CapsPay.view.adminview.client.clientotherpaycostcodes.ClientOtherPayCostCodeDetail',
              'CapsPay.view.adminview.client.clientgrosscostcodes.ClientGrossCostCodeDetail',
              'CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingDetail',
              'CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDate',
              'CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplier',
              'CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetail',
              'CapsPay.view.adminview.client.clientfees.ClientFee',
			  
			   /*OT rules view*/
              'CapsPay.view.adminview.rules.otrules.OtRule',
              'CapsPay.view.adminview.rules.otlongdayrule.OtLongDayRule',
              'CapsPay.view.adminview.rules.otruleassignment.OtRuleAssignment',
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
			  
			  /* Setup views*/
              'CapsPay.view.adminview.setup.contracts.Contracts',
              'CapsPay.view.adminview.setup.offices.Office',
              'CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocation',
              'CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocation',
              'CapsPay.view.adminview.setup.unions.Union',
              'CapsPay.view.adminview.setup.contractunions.ContractUnion',
              'CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeduction',
              'CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefit',
              'CapsPay.view.adminview.setup.contractunionschedules.ContractUnionSchedule',
              'CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupation',
              'CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScale',
              'CapsPay.view.adminview.setup.unionholidays.UnionHoliday',
              'CapsPay.view.adminview.setup.holidaydates.HolidayDate',
              'CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPool',
              'CapsPay.view.adminview.setup.productline.ProductLine',
              'CapsPay.view.adminview.setup.diskformat.DiskFormat',
              'CapsPay.view.adminview.setup.costgroup.CostGroup',
              'CapsPay.view.adminview.setup.wcgroup.WcGroup',
              'CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetails',
              'CapsPay.view.adminview.setup.wccode.WcCode',
              'CapsPay.view.adminview.setup.deductionlimits.DeductionLimit',
              'CapsPay.view.adminview.setup.categorytype.CategoryType',
              'CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReduction',
              'CapsPay.view.adminview.setup.overheadtype.OverHeadType',
              'CapsPay.view.adminview.setup.benefitgroup.BenefitGroup',
              'CapsPay.view.adminview.setup.paymenttype.PaymentType',
              'CapsPay.view.adminview.setup.deductiontypes.DeductionType',
              'CapsPay.view.adminview.setup.feetype.FeeType',
              'CapsPay.view.adminview.setup.mincallsetup.MinCallSetUp',
              'CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetails',
              'CapsPay.view.adminview.setup.signatorymaintenance.SignatoryMaintenance',
              'CapsPay.view.adminview.setup.salesperson.Salesperson',
			    /* Security Views*/
              'CapsPay.view.adminview.security.roles.Roles',
              'CapsPay.view.adminview.security.users.Users',
			  /*EOR detail view*/
              'CapsPay.view.adminview.eor.eormaintenance.EorMaintenance',
              'CapsPay.view.adminview.eor.glaccount.GLAccount',
              'CapsPay.view.adminview.eor.eorsui.EorSui',
              'CapsPay.view.adminview.eor.billingsui.BillingSui',
              'CapsPay.view.adminview.eor.bankaccount.BankAccount',
              'CapsPay.view.adminview.eor.taxpayments.TaxPayment',
			  /*System views*/
              'CapsPay.view.adminview.system.lookuptable.LookUpTable',
              'CapsPay.view.adminview.system.hirelocation.HireLocation',
              'CapsPay.view.adminview.system.location.Location',
              'CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinition',
              'CapsPay.view.adminview.system.stateminimumwages.StateMinimumWage',
              'CapsPay.view.adminview.system.trackingkeysets.TrackingKeySet',
              'CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinition',
              'CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTax',
              'CapsPay.view.adminview.system.nonsymmetrytaxlocation.NonSymmetryTaxLocation',
              'CapsPay.view.adminview.system.holidaydefinitions.HolidayDefinition',
              'CapsPay.view.adminview.system.wctypes.WcType',
              'CapsPay.view.adminview.system.wcmapping.WcMapping',
              'CapsPay.view.adminview.system.workzones.WorkZone',
              'CapsPay.view.adminview.system.workstatus.WorkStatus',
              'CapsPay.view.adminview.system.paytypemapping.PayTypeMapping',
              'CapsPay.view.adminview.system.systemprinters.SystemPrinter',
			   /*Reports views*/
              'CapsPay.view.adminview.reports.reportgroup.ReportGroup',
              'CapsPay.view.adminview.reports.reportgroupdetail.ReportGroupDetail',
			 /* Main App - Client*/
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
              'CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenance',
			  /*Reports*/
			  'CapsPay.view.mainview.reports.reportmanager.ReportManager',
              'CapsPay.view.mainview.reports.submitreports.SubmitReport'
			  
			  
	],
    launch: function () {
       // function is used to update the layout after window resize
    	Ext.on('resize',function(){
    		Ext.ComponentQuery.query('#centerTabPanelItemId')[0].updateLayout();
    	});
   
    	// It's important to note that this type of application could use
        // any type of storage, i.e., Cookies, LocalStorage, etc.
        var loggedIn;
        // Check to see the current value of the localStorage key
        loggedIn = sessionStorage.getItem("CapsPayLoggedIn");

        // This ternary operator determines the value of the TutorialLoggedIn key.
        // If TutorialLoggedIn isn't true, we display the login window,
        // otherwise, we display the main view
		//Ext.widget(true ? 'app-main' : 'login');
         Ext.widget(loggedIn ? 'app-main' : 'login');
        
        Ext.Ajax.on('requestexception', function(conn, response, options, e) {
        	  // do stuff
        	var message = '';
        	if (response.status == 440) {
        		message = 'Your session is expired/timeout. Please login again.';
   			} else if (response.status == 0) {
   				message = 'Server is not available. Please login after sometime.';
   			} else if (response.status == 401) {
   				message = 'Un-authorized access.';
   			}
        	// show message if any thing happend wrong
        	if(response.status != -1) {
	        	Ext.Msg.show({
	    			title : 'Error',
	    			msg : message,
	    			buttons : Ext.Msg.OK,
	    			icon : Ext.Msg.Error,
	    			fn : function(btn) {
	    				var mainView = Ext.ComponentQuery.query('app-main')[0];
	    				if (mainView) {
	    					mainView.destroy();
	    				}
	    				// clear the session storage
	    				sessionStorage.removeItem("CapsPayLoggedIn");
	    				Ext.Ajax.setDefaultHeaders({'securedToken': ''});
	    				// Open login window
	    				Ext.widget('login');
	    			}
	    		});
        	}
        	
        });
    },

    onAppUpdate: function () {
        Ext.Msg.confirm('Application Update', 'This application has an update, reload?',
            function (choice) {
                if (choice === 'yes') {
                    window.location.reload();
                }
            }
        );
    }
});
