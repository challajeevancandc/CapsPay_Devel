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
		 var me = this;
		 
		 if (me.store) {
			 var r = me.findRecord(me.displayField, me.getRawValue()); 
			 if (!r.data) {
				 me.lastSelection = [];
				 me.setValue('');
			 }
		 }
    	 me.callOverridden();
     },
     
     doLocalQuery: function(queryPlan) {
    	 var me = this, store = me.getStore();
    	 
    	 if (store) {
    		 me.callParent(arguments);
    	 }
    	 
     }
});

Ext.override(Ext.data.proxy.Ajax, { timeout: 360000 });
Ext.Ajax.setTimeout(360000);
Ext.define('CapsPay.Application', {
    extend: 'Ext.app.Application',
    
    name: 'CapsPay',

   views:[
           'CapsPay.view.login.Login',
           'CapsPay.view.changepassword.ChangePassword',
           'CapsPay.view.forgetpassword.ForgetPassword',
           'CapsPay.view.main.Main'
           ],
    stores : ['CapsPay.store.ServiceCommunication'],
    requires : [
				 'CapsPay.view.login.Login',
				 'CapsPay.view.changepassword.ChangePassword',
				 'CapsPay.view.forgetpassword.ForgetPassword',
				 'CapsPay.view.main.Main',
				 'CapsPay.view.common.note.NoteWindow',
				 'CapsPay.view.common.signatory.SignatorySearchWindow',
				 'CapsPay.view.loginusers.LoginUsers',
				 
				/*common field used */
				'Ext.form.Panel',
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
				'CapsPay.view.common.ComboGrid',

				'CapsPay.util.Helper',
				'CapsPay.view.common.CustomTextField',
				'CapsPay.util.Validation',
				'Ext.grid.filters.Filters',
				'CapsPay.util.Permission',
				'CapsPay.util.grid.MultiSearch',
				//'CapsPay.util.Overrides',
				/*Common views*/
              'CapsPay.view.common.CustomNumberField',
              'CapsPay.view.common.CustomNegitiveNumberField',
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
              'CapsPay.view.adminview.client.clientsicktimeaccrualrules.ClientSickTimeAccrualRules',
              'CapsPay.view.adminview.client.clientemployeesicktimeaccrual.ClientEmployeeSickTimeAccrual',
              'CapsPay.view.adminview.client.clientbankinginformation.ClientBankingInformation',
			  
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
              'CapsPay.view.adminview.rules.clientsicktimepool.ClientSickTimePool',
              'CapsPay.view.adminview.rules.poolsicktimeaccrualrules.PoolSickTimeAccrualRules',
              'CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodes',
			  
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
              'CapsPay.view.adminview.security.departments.Departments',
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
              'CapsPay.view.mainview.client.clientemployee.ClientEmployee',
              'CapsPay.view.mainview.client.accruedfringes.AccruedFringes',
              'CapsPay.view.mainview.client.projects.Projects',
              'CapsPay.view.mainview.client.clientcoi.ClientCOI',
              'CapsPay.view.mainview.client.clientrebates.ClientRebates',
              'CapsPay.view.mainview.client.clientprotocols.ClientProtocols',
              /*Batch*/
              'CapsPay.view.mainview.batch.timecards.Timecard',
              'CapsPay.view.mainview.batch.batchfee.BatchFee',
              'CapsPay.view.mainview.batch.batchdeductions.BatchDeduction',
              'CapsPay.view.mainview.batch.unclaimedtimecards.UnclaimedTimecardsWin',
              'CapsPay.view.mainview.batch.batchexpensecostcodes.BatchExpenseCostCode',
              'CapsPay.view.mainview.batch.batchgrosscostcodes.BatchGrossCostCode',
              'CapsPay.view.mainview.batch.batchotherpaycostcodes.BatchOtherPayCostCode',
              /*Project*/
              'CapsPay.view.mainview.project.projectemployee.ProjectEmployee',
              'CapsPay.view.mainview.project.projectlocations.ProjectLocations',
              'CapsPay.view.mainview.project.batches.Batches',
              'CapsPay.view.mainview.project.projectaccrued.ProjectAccrued',
              'CapsPay.view.mainview.project.reportgroupdetail.ProjectReportGroupDetail',
              'CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroup',
              'CapsPay.view.mainview.project.projectbatchfee.ProjectBatchFee',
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
              'CapsPay.view.common.eoremployeesearch.EorEmployeeSearch',
              'CapsPay.view.mainview.eor.consolidate.Consolidate',
              'CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAudit',
              'CapsPay.view.mainview.eor.invoicing.Invoice',
              'CapsPay.view.mainview.eor.invoicebalance.InvoiceBalance',
              'CapsPay.view.mainview.eor.directdepositautomation.DirectDepositAutomation',
              'CapsPay.view.mainview.eor.positivepayautomation.PositivePayAutomation',
              'CapsPay.view.mainview.eor.voidadjustment.VoidAdjustment',
              'CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenance',
              'CapsPay.view.mainview.eor.arachdebit.ARACHDebits',
			  /*Reports*/
			  'CapsPay.view.mainview.reports.reportmanager.ReportManager',
              'CapsPay.view.mainview.reports.submitreports.SubmitReport',
              /*timecards view like hour card, crew card, venue card , sag card and extra card*/
              'CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecard',
              'CapsPay.view.timecard.crewtimecard.CrewTimecard',
              'CapsPay.view.timecard.onedaysagtimecard.OneDaySagTimecard',
              'CapsPay.view.mainview.eor.invoicing.adjusttaxes.EorTaxes',
              'CapsPay.view.mainview.eor.invoicing.AdjustBilling',
              'CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodeImportStore',
              'CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsImportWindowImportStore',
              'CapsPay.view.adminview.setup.costgroupdetails.OverHeadTypeImportWindowImportStore',
              'Gearbox.*'
	],
	
	getParameterByName : function(name) {
	    name = name.replace(/[\[]/, "\\[").replace(/[\]]/, "\\]");
	    var regex = new RegExp("[\\?&]" + name + "=([^&#]*)"),
	        results = regex.exec(location.search);
	    return results === null ? "" : decodeURIComponent(results[1].replace(/\+/g, " "));
	},
	
	
    launch: function () {
    	//initialize the tooltip
    	Ext.tip.QuickTipManager.init();
    	var windowName = this.getParameterByName("windowName");
    	var loading = document.getElementById('intialLoadinMask');
    	
    	if (loading) {
    		document.body.removeChild(loading);
    	}
   
    	if(windowName == "") {
    		// Check to see the current value of the localStorage key
            var loggedIn = sessionStorage.getItem("CapsPayLoggedIn");
            
            if(window.isExternal == 1) {
            	var loggedIn = sessionStorage.getItem("CapsPayLoggedIn");
                // This ternary operator determines the value of the TutorialLoggedIn key.
                // If TutorialLoggedIn isn't true, we display the login window,
                // otherwise, we display the main view
        		//Ext.widget(true ? 'app-main' : 'login');
                 Ext.widget(loggedIn ? 'app-main' : 'login');
            } else {
            	var accessToken = window.myvar;
            	var secureOktaToken = localStorage.getItem('securedToken');
            		//window.myvar;
            	if(!accessToken && secureOktaToken){
            		accessToken = secureOktaToken;
            	} 
            	
            	if(!accessToken){
            		var accessToken = localStorage.getItem('access_token');
            		if(!accessToken) {
            			console.log("No accessToken");
            			location.href = window.oktaLoginUrl+"?fromURI="+window.currentHost;
            			return;
            		}
            	}
            	
            	
            	Ext.Ajax.request({
            		url : 'loginController/oktaValidate',
					timeout : 360000,
					method : 'POST',
					headers : {
						"Accept" : "application/json"
					},
					params : accessToken,
					success : function(response) {
						try {
							Helper.pwd = accessToken;
							var result = Ext.decode(response.responseText);
							if (result.length > 1) {
								var loginUsers = Ext.create('CapsPay.view.loginusers.LoginUsers');
								var loginUsersController = loginUsers.getController();
								loginUsersController.parentViewController = this;
								loginUsers.down('#loginUsersGridItemId').getStore().loadData(result);    						
							} else {
		    					if (result[0].loginSuccess) {
		    						Helper.setLoginData(result[0]);
		    						var currentDate = new Date();
		    						Helper.CURRENT_YEAR = currentDate.getFullYear();
		    						// store secured token for timecard communications
		    						localStorage.setItem('securedToken', result[0].securedToken);
		    						// store user and header information in local storage    						
		    						localStorage.setItem('userId', result[0].userId);
		    						localStorage.setItem('securityUserId', result[0].securityUserId);
		    						Helper.setLoginUserId(result[0].securityUserId);
		    						if (result[0].eorId != 0 || result[0].clientId != 0) {
		    							localStorage.setItem('eorId', result[0].eorId);
		    							localStorage.setItem('clientId', result[0].clientId);
		    							localStorage.setItem('clientName', result[0].clientName);
		    							localStorage.setItem('projectId', result[0].projectId);
		    							localStorage.setItem('batchId', 0);
		    							localStorage.setItem('batchType', '');
		    						} else {
		    							if (localStorage.getItem('eorId')) {
		    								localStorage.setItem('eorId', localStorage.getItem('eorId'));
		    							} else {
		    								localStorage.setItem('eorId', 0);
		    							}
		    							if (localStorage.getItem('clientId')) {
		    								localStorage.setItem('clientId', localStorage.getItem('clientId'));
		    							} else {
		    								localStorage.setItem('clientId', 0);
		    							}
		    							if (localStorage.getItem('clientName')) {
		    								localStorage.setItem('clientName', localStorage.getItem('clientName'));
		    							} else {
		    								localStorage.setItem('clientName', '');
		    							}
		    							if (localStorage.getItem('projectId')) {
		    								localStorage.setItem('projectId', localStorage.getItem('projectId'));
		    							} else {
		    								localStorage.setItem('projectId', 0);
		    							}
		    							if (localStorage.getItem('batchId')) {
		    								localStorage.setItem('batchId', localStorage.getItem('batchId'));
		    							} else {
		    								localStorage.setItem('batchId', 0);
		    							}
		    							if (localStorage.getItem('batchType')) {
		    								localStorage.setItem('batchType', localStorage.getItem('batchType'));
		    							} else {
		    								localStorage.setItem('batchType', '');
		    							}
		    						}
		    						// for permission
		    						if (result[0].userSecurables) {
		    							Permission.setUserSecurablesList(result[0].userSecurables);
		    						}
		    						if (result[0].userRoles) {
		    							Permission.setUserRolesList(result[0].userRoles);
		    							// Permission.setIsMasterAdmin(Permission.isUserAdmin(result.userRoles));
		    						}
		    						if (result[0].admin) {
		    							Permission.setIsMasterAdmin(result[0].admin);
		    						} else {
		    							Permission.setIsMasterAdmin(false);
		    						}
		    						// Add the main view to the viewport
		    						Ext.widget('app-main');
		    						// Display login user
		    						var systemMsg = '<p id="prodMaintenanceMsg" class="capspay marquee"><span>' + result[0].systemMessage + '</span></p>';
		    						Ext.ComponentQuery.query('#loggedInUserDisplayLbl')[0].setText(Ext.util.Format.ellipsis(result[0].userId, 25, false));
		    						Ext.Ajax.setDefaultHeaders({
		    							'securedToken' : result[0].securedToken
		    						});
		    						
		    						if (result[0].systemMessage != undefined && result[0].systemMessage != "") {
		    							Ext.get('prodMaintenanceMessage').update(systemMsg);
		    							Ext.Msg.show({
		    								title : 'Info',
		    								msg : result[0].systemMessage,
		    								icon : Ext.Msg.INFO,
		    								buttons : Ext.Msg.OK
		    							});
		    						}

		    					} else if (result[0].systemDown == true) {
	    							Ext.Msg.show({
	    								title : 'Error',
	    								msg : result[0].systemMessage,
	    								icon : Ext.Msg.ERROR,
	    								buttons : Ext.Msg.OK
	    							});
	    						}
							}
						} catch (ex) {
							// Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
							if (ex.Message) {
								Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
							}
						}
					},
					failure : function(response) {
						console.log("No accessToken");
						window.localStorage.clear();
						//Ext.Msg.alert('Status', 'Internal server error, Please try later');
	            	    location.href = window.oktaLoginUrl+"?fromURI="+window.currentHost;
	            		return;
					}
            	});
            }
    	} else {
    		// added secured token
			Ext.Ajax.setDefaultHeaders({
				'securedToken': localStorage.getItem('securedToken')
			});
    		var payCardId = sessionStorage.getItem("tc_payCardId");
			var timecardSearchEorEmployee = (sessionStorage.getItem("tc_timecardSearchEorEmployee") == null)? "Y" : sessionStorage.getItem("tc_timecardSearchEorEmployee");
    		var isEmployeePunches = (sessionStorage.getItem("tc_allowEmployeePunches") == "1") ? true : false;
    		var isForceNoFringeCalculation = (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1") ? true : false;
			var timecardType = sessionStorage.getItem("tc_timecardType") ;
			var contractType = sessionStorage.getItem("tc_contractType") ;
			var clientType = sessionStorage.getItem("tc_clientType") ;
			var wCompTypeCode = sessionStorage.getItem("tc_wComp") ;
			var userId = sessionStorage.getItem("tc_userId") ;
    		var venueShowMaint = sessionStorage.getItem("tc_venueUseShowMaint") ;
    		var authSplitPercent = sessionStorage.getItem("tc_authSplitScreenPct") ;
    		var authSplitUnit = sessionStorage.getItem("tc_authSplitScreenUnits") ;
			if(timecardType == "C") {
    			timecardType == "CREW";
    		}
    		if(timecardType == "C2") {
    			timecardType == "CREW2";
    		}
    		if( contractType == null || contractType.length < 1) {
    			contractType = "COMMERCIAL";
    		}
    		if( clientType == null || clientType.length < 1) {
    			clientType = "";
    		}
    		if( wCompTypeCode == null || wCompTypeCode.length < 1) {
    			wCompTypeCode = "";
    		}
    		if( userId == null || userId.length < 1) {
    			Helper.setExternalUse(true);
    			payCardId = 0;
    		} else {
    			Helper.setExternalUse(false);
    		}
    		
    		if( venueShowMaint == null || venueShowMaint.length < 1) {
    			if(Helper.isVenue(clientType, timecardType )) {
    				venueShowMaint = "1";
    			} else {
    				venueShowMaint = "0";
    			}
    		}
    		
    		var ssnLabel = "";
    		if(Helper.isVenue(clientType, timecardType )) {
    			ssnLabel = "EID";
    		} else {
    			ssnLabel = "SSN";
    		}
    		
    		if( authSplitPercent == null || authSplitPercent.length < 1) {
    			authSplitPercent = "0";
    		}
    		if( authSplitUnit == null || authSplitUnit.length < 1) {
    			authSplitUnit = "0";
    		}
    		
    		var isAdmin = (sessionStorage.getItem("tc_isMasterAdmin") == "1") ? true : false;
    		var auth_editFringe = (sessionStorage.getItem("tc_editFringe") == "1") ? true : false;
    		var auth_rwPriv = (sessionStorage.getItem("tc_isTimecardPermission") == "1") ? true : false;
    		
			if("bx" == sessionStorage.getItem("tc_payCardId")) {
    			var batchNumber = sessionStorage.getItem("tc_batchNumber");
    			var userId = sessionStorage.getItem("tc_batchNumber");
    			var onlyFlaggedTimecard = (sessionStorage.getItem("tc_onlyFlagged") == '1') ? true : false ;
    			if(batchNumber != 0) {
    				// write code here for compute batch
    				//computeBatch(batchNumber, userId, onlyFlaggedTimecard);
    			} else {
    				Helper.setExternalUse(true);
    				payCardId = 0;
    			}
    		} else {
    			/*if((timecardType == "HRC") && (!Helper.isClientUser())) {
    				var timecardView = Ext.create("CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecard");
    	    		var hourcardController = timecardView.getController();
    	    		hourcardController.currentClientData = Helper.getCurrentClientData();
    	    		hourcardController.currentProjectData = Helper.getCurrentProjectData();
    	    		hourcardController.loginData = Helper.getLoginData();
    			} 
    			else if(!(timecardType == "1S")){
    				
    			} else {
    				
    			}*/
    			if(!Helper.getExternalUse()) {
        			//this.showTimecard();
    				if (timecardType == "1S") {
    					var timecardView = Ext.create("CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecard");
    				}
    				else if((timecardType == "HRC") && (!Helper.isClientUser())) {
    					// open hour time card window
    					var timecardView = Ext.create("CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecard");
        	    		var hourcardController = timecardView.getController();
        	    		//setting the project info
        	    		hourcardController.setProjectInfo(sessionStorage.getItem('projectName'), sessionStorage.getItem("tc_batchNumber"), userId, '');
        	    		if(payCardId != 0 && payCardId != null && payCardId != -1) {
        	    			hourcardController.fetchHourTimecard();
        	    		} else {
        	    			//open employee serach window
        	    			hourcardController.showEmployeeSearchWindow(true);
        	    		}
        	    		hourcardController.currentClientData = Helper.getCurrentClientData();
        	    		hourcardController.currentProjectData = Helper.getCurrentProjectData();
        	    		hourcardController.loginData = Helper.getLoginData();
    				}
    				else {
    					var timecardView = Ext.create("CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecard");
    				}
        		}
    		}
    	}
    	
    	Ext.Ajax.on('beforerequest', function(conn, response, options, e) {
    		if(window.isExternal == 0 && window.regenerateToken == 1 && window.isSessionExpired == 0) {
    			// used by okta auth.js
				var currentHost = window.location.href;
		      	window.currentHost=currentHost;
				var n = currentHost.indexOf('#');
				if (n > 0) {
					currentHost = currentHost.substring(0, n != -1 ? n : currentHost.length);
				}
				var oktaAuthConfig = {		
					url:  window.issuerUrl, //issuerUrl
					// Optional config
					issuer: window.issuer,
					clientId: window.clientId,
					redirectUri: currentHost, //redirectUri	
					// TokenManager config
					tokenManager: {
						storage: 'sessionStorage'
					}
				}
				var authClient = new OktaAuth(oktaAuthConfig);
				window.authClient = authClient;
			    authClient.token.getWithoutPrompt({
			    	responseType: ['token'],
			    	scopes: [ 'openid', 'profile', 'email', 'phone' ]
			    }).then(function(tokenOrTokens) {
			    	//console.log(tokenOrTokens);
			    	var accessToken = tokenOrTokens[0].accessToken;
			    	//To access globally in Application 
			    	Helper.pwd = accessToken;
			    	//console.log("*");
			    	window.regenerateToken = 0;
			    	//To decode access token
			    	var playload = JSON.parse(atob(tokenOrTokens[0].accessToken.split('.')[1]));
				   // console.log(playload);
			    }).catch(function(err) {
			    	console.log('err', err);
			    });
		
    		} else {
    			if(window.isSessionExpired == 1) {
    				Ext.getCmp('headerPanel').getController().onLogOffBtnClick();
    			}
    			//var controllerInstance = CapsPay.app.getController('CapsPay.view.header.HeaderController');
    			
    		}
    		      
    		var x = document.getElementsByTagName("META");
            var token = "";
            var headerVal = "";
            var i;
            for(i = 0; i < x.length; i++) {
                if(x[i].name =="_csrf") {
                    token = x[i].content;
                } else if (x[i].name=="_csrf_header") {
                    headerVal = x[i].content;
                }
            }
    		var auth = null;
    		if(Helper.getLoginData() != null) {
    			var userName = Helper.getLoginData().userId;
    			var pass = Helper.pwd;
    			var tok = userName + ':' + pass +'#PWD#'+ new Date();
    			var hash = Ext.util.Base64.encode(tok);
    			  //return "Basic " + hash;
    			auth = "Basic " + hash;
    		} 
    		Ext.Ajax.setDefaultHeaders({
    			 'X-XSRF-TOKEN' : token,
    			 'isExternal' : window.isExternal==0?false:true,
				'Authorization' : auth
			});
    	});    	
    	
        Ext.Ajax.on('requestexception', function(conn, response, options, e) {
        	  // do stuff
        	var message = '';
        	if (response.status == 440) {
        		message = 'Your session is expired/timeout. Please login again.';
   			} else if (response.status == 0) {
   				message = 'Server is not available. Please login after sometime.';
   			} else if (response.status == 401) {
   				message = 'Un-authorized access.';
   			} else if (response.status == 400) {
   				if(response.responseText=="Session Expired"){
   					response.status = 500;
   					message = "Session expired";
   				} else {
   					message = "Invalid operation. Please contact capspay system support.";
   				}
   			} else if (response.status == 500 && response.responseText.indexOf("Session Expired") == -1) {
   				message = "Session expired";
   			} else {
   				message = "Internal server error";
   			}
        	
        	// show message if any thing happend wrong
        	if(response.status != -1 && ! Ext.isEmpty(message)) {
	        	Ext.Msg.show({
	    			title : 'Error',
	    			msg : message,
	    			buttons : Ext.Msg.OK,
	    			icon : Ext.Msg.Error,
	    			fn : function(btn) {
	    				//console.log(response.status);
	    				if (response.status != 400) {
		    				Ext.WindowManager.each(function(cmp) {
		    					cmp.destroy(); 
		    				});
		    				// clear the session storage
		    				sessionStorage.removeItem("CapsPayLoggedIn");
		    				//resetting the params on error
		    				Helper.setIsAdminApp(true);
		    				// Open login window
							if (window && window.location && response.status == 440){
								window.isSessionExpired == 1;

								Helper.setIsAdminApp(true);
								Ext.Ajax.setDefaultHeaders ({
									'securedToken' : ''
								});
								var oktaLoginUrl = window.oktaLoginUrl;
		                        var internalOktaSessionCloseUrl = window.internalOktaSessionCloseUrl;
		                        var externalOktaSessionCloseUrl = window.externalOktaSessionCloseUrl;
		                        var oktaLogoutUrl = window.oktaLogoutUrl;
								Ext.Ajax.on("beforerequest",function(con) {
								  	con.setUseDefaultXhrHeader(false);
								  	con.setWithCredentials(true);
								}); 

								Ext.Ajax.request({
								    url : internalOktaSessionCloseUrl,
									timeout : 360000,
									method : 'DELETE',
									success : function(response) {							
										console.log("internal okta logout");
									},
									failure : function(response) {
										window.localStorage.clear();
										location.href = oktaLoginUrl;
					            		return;
									}
								});
								Ext.Ajax.request({
								    url : externalOktaSessionCloseUrl,
									timeout : 360000,
									method : 'DELETE',
									success : function(response) {
										var authClient= window.authClient;
										authClient.signOut()
										.then(function() {
											console.log('successfully logged out');
										})
										.fail(function(err) {
											console.error(err);
										});
										window.localStorage.clear();
										location.href = oktaLogoutUrl;
									},
									failure : function(response) {
										window.localStorage.clear();
										location.href = oktaLoginUrl;
										Ext.Ajax.request({
										    url : 'loginController/logout',
											timeout : 360000,
											method : 'GET',
											success : function(response) {							
												console.log("external  logout");
												console.clear();
												window.localStorage.clear();
											},
											failure : function(response) {
												window.localStorage.clear();
							            		return;
											}
										});
					            		return;
									}
								});
								Ext.Ajax.request({
								    url : 'loginController/logout',
									timeout : 360000,
									method : 'GET',
									success : function(response) {							
										console.log("external  logout");
										console.clear();
										window.localStorage.clear();
									},
									failure : function(response) {
										window.localStorage.clear();
										location.href = oktaLogoutUrl;
									}
								});
							
								//window.localStorage.clear();
								//window.location.reload();
							} else	{
								if (window.isExternal == 1) {
									// Open login window
									var mainView = Ext.ComponentQuery.query('app-main')[0];
				    				if (mainView) {
				    					mainView.destroy();
				    				}
									window.localStorage.clear();
									window.location.reload();
				            		return;
								} else {
									window.isSessionExpired == 1;

									Helper.setIsAdminApp(true);
									Ext.Ajax.setDefaultHeaders ({
										'securedToken' : ''
									});
									var oktaLoginUrl = window.oktaLoginUrl;
			                        var internalOktaSessionCloseUrl = window.internalOktaSessionCloseUrl;
			                        var externalOktaSessionCloseUrl = window.externalOktaSessionCloseUrl;
			                        var oktaLogoutUrl = window.oktaLogoutUrl;
									Ext.Ajax.on("beforerequest",function(con) {
									  	con.setUseDefaultXhrHeader(false);
									  	con.setWithCredentials(true);
									}); 

									Ext.Ajax.request({
									    url : internalOktaSessionCloseUrl,
										timeout : 360000,
										method : 'DELETE',
										success : function(response) {							
											console.log("internal okta logout");
										},
										failure : function(response) {
											window.localStorage.clear();
											location.href = oktaLoginUrl;
						            		return;
										}
									});
									Ext.Ajax.request({
									    url : externalOktaSessionCloseUrl,
										timeout : 360000,
										method : 'DELETE',
										success : function(response) {
											var authClient= window.authClient;
											authClient.signOut()
											.then(function() {
												console.log('successfully logged out');
											})
											.fail(function(err) {
												console.error(err);
											});
											window.localStorage.clear();
											location.href = oktaLogoutUrl;
										},
										failure : function(response) {
											window.localStorage.clear();
											location.href = oktaLoginUrl;
											Ext.Ajax.request({
											    url : 'loginController/logout',
												timeout : 360000,
												method : 'GET',
												success : function(response) {							
													console.log("external  logout");
													console.clear();
													window.localStorage.clear();
												},
												failure : function(response) {
													window.localStorage.clear();
								            		return;
												}
											});
						            		return;
										}
									});
									Ext.Ajax.request({
									    url : 'loginController/logout',
										timeout : 360000,
										method : 'GET',
										success : function(response) {							
											console.log("external  logout");
											console.clear();
											window.localStorage.clear();
										},
										failure : function(response) {
											window.localStorage.clear();
											location.href = oktaLogoutUrl;
										}
									});
								
									//window.localStorage.clear();
									//window.location.reload();
								}
							}				
								
	    				}
	    			}
	    		});
        	}        	
        });
    },

    onAppUpdate: function () {
    	window.location.reload();
    }
});
