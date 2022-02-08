/**
 * view controller of EmployeeWorkedByState view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employeeworkedbystate.EmployeeWorkedByStateController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.inquiry-employeeworkedbystate-viewctrl',

	onEmployeeWorkedByStateViewRender : function() {
		// Write code here to populate default values in view after view render
		var me = this;
		me.lookupReference('txtSSN').focus(false, 10);
		var employeeWorkedByStateOfficeStore = me.getStore('OfficeComboList');
		employeeWorkedByStateOfficeStore.load(function(records, operation, success) {
			if (success && records.length > 0) {
				me.getStore('OfficeComboList').insert(0, {
					'officeId' : 0,
					'processCenterName' : '* - ALL OFFICES'
				});
			}
		});
	},

	onGridRecordSelect : function() {
	},

	onRowDoubleClick : function() {
		var me = this;
		var currentForm = me.lookupReference('empWorkedByStateForm').getValues();
		var selectedRecord = me.lookupReference('employeeWorkedByStateGrid').getSelectionModel().getSelection()[0].data;
		var workStartDate = selectedRecord.workStartDate;
		var workEndDate = selectedRecord.workEndDate;
		var drillId = currentForm.drillId;
		if (drillId == '1') {
			var ssn = currentForm.ssn;
			var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
			if (ssn) {
				// get the tabitem and remove it from tabpanel after eor change
				var employeeTab = Ext.ComponentQuery.query('inquiry-employee', tabPanel)[0];
				if (employeeTab != undefined) {
					tabPanel.remove(employeeTab);
				}
				// Write code here for Client Emp
				Helper.showScreen("Employee", "Employee", "table-icon", 'inquiry-employee', me, false);
				var employeeInquiryView = Ext.ComponentQuery.query('inquiry-employee')[0];
				var employeeInquiryViewController = employeeInquiryView.getController();
				employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				employeeInquiryViewController.lookupReference('cbWorkStartDate').setValue(0);
				employeeInquiryViewController.lookupReference('workStartDateFrom').setValue(workStartDate);
				employeeInquiryViewController.lookupReference('workStartDateTo').setValue(workEndDate);
				employeeInquiryViewController.loadEorEmployeeList();
			}
		} else {
			var ssn = currentForm.ssn;
			var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
			if (ssn) {
				// get the tabitem and remove it from tabpanel after eor change
				var employeeTab = Ext.ComponentQuery.query('eor-eoremployee', tabPanel)[0];
				if (employeeTab != undefined) {
					tabPanel.remove(employeeTab);
				}
				// Write code here for Client Emp
				Helper.showScreen("EOR Employee", "EOR Employee", "table-icon", 'eor-eoremployee', me, false);
				var employeeInquiryView = Ext.ComponentQuery.query('eor-eoremployee')[0];
				var employeeInquiryViewController = employeeInquiryView.getController();
				employeeInquiryViewController.lookupReference('txtSSN').setValue(ssn);
				employeeInquiryViewController.loadEorEmployeeList();
			}
		}
	},
	onWorkStartDateChange : function(field, newVal, oldVal, eOpts) {
		this.enableDateField(field, 'fromWorkStartDate', 'toWorkStartDate');
	},
	onCheckDateChange : function(field, newVal, oldVal, eOpts) {
		this.enableDateField(field, 'fromCheckDate', 'toCheckDate');
	},
	enableDateField : function(field, fromRef, toRef) {
		if (!field.getValue()) {
			this.lookupReference(fromRef).setValue(new Date());
			this.lookupReference(toRef).setValue(new Date());
		} else {
			this.lookupReference(fromRef).setValue('');
			this.lookupReference(toRef).setValue('');
		}
	},
	onEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.getEmployeeWorkedByStateList();
		}
	},
	onSelect : function() {
		var me = this;
		me.getEmployeeWorkedByStateList();
	},

	onSelectWeek : function(field, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('showWeekly').setValue(true);
		}
		me.getEmployeeWorkedByStateList();
	},
	onClearBtnClick : function(btn) {
		var me = this;
		me.lookupReference('empWorkedByStateForm').reset();
		me.getStore('employeeWorkedByStateList').removeAll();
		me.lookupReference('dspTotalUnits').setValue(0.00);
		me.lookupReference('dspGross').setValue(0.00);
		me.lookupReference('dspTotalDays').setValue(0.00);
		me.lookupReference('dspTaxable').setValue(0.00);
		me.lookupReference('dspNonTaxable').setValue(0.00);
		// code to reset the paging toolbar
		var pagingToolbar = Ext.ComponentQuery.query('pagingtoolbar', me.getView())[0];
		me.getStore('employeeWorkedByStateList').totalCount = me.getStore('employeeWorkedByStateList').count(); // update the totalCount property of Store
		pagingToolbar.onLoad();
		pagingToolbar.updateInfo();
	},
	onSearchBtnClick : function(btn) {
		var me = this;
		me.getStore('employeeWorkedByStateList').currentPage = 1;
		if (me.validateEmployee()) {
			me.getEmployeeWorkedByStateList();
		}
	},
	onCSVBtnClick : function(btn) {
		var me = this;
		var currentForm = me.lookupReference('empWorkedByStateForm').getValues();
		if (me.lookupReference('employeeWorkedByStateGrid').getStore().data.length > 0) {
			var paramsObject = {
				eorEmployeeId : currentForm.eorEmployeeId,
				officeId : currentForm.officeId,
				searchState : currentForm.state,
				allCheckDates : currentForm.isCheckDate ? 1 : 0,
				allWorkDates : currentForm.isWorkStartDate ? 1 : 0,
				workDateFrom : currentForm.workDateFrom ? currentForm.workDateFrom : '',
				workDateTo : currentForm.workDateTo ? currentForm.workDateTo : '',
				checkDateFrom : currentForm.fromCheckDate ? currentForm.fromCheckDate : '',
				checkDateTo : currentForm.toCheckDate ? currentForm.toCheckDate : '',
				consolidateBy : currentForm.showTotals == 'showDailyTotal' ? 1 : 2,
				weekStartDay : currentForm.endOfWeek == 'sunday' ? 2 : 1,
				sortColumn : 'workStartDate',
				sortOrder : 'ASC'
			};
			me.sendAjaxRequestforEmployeeWorkedByState('submitReportController/getEmployeeWorkedByStateListCsv', paramsObject);
		} else {
			Helper.showMessage('Error', 'There are no rows to export.', null, Ext.MessageBox.ERROR);
		}
	},

	sendAjaxRequestforEmployeeWorkedByState : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?eorEmployeeId=" + paramsObject.eorEmployeeId + "&officeId=" + paramsObject.officeId + "&searchState=" + paramsObject.searchState + "&allCheckDates=" + paramsObject.allCheckDates + "&allWorkDates=" + paramsObject.allWorkDates + "&workDateFrom="
				+ paramsObject.workDateFrom + "&workDateTo=" + paramsObject.workDateTo + "&checkDateFrom=" + paramsObject.checkDateFrom + "&checkDateTo=" + paramsObject.checkDateTo + "&consolidateBy=" + paramsObject.consolidateBy + "&weekStartDay=" + paramsObject.weekStartDay + "&startIndex=" + 0
				+ "&sortColumn=" + paramsObject.sortColumn + "&sortOrder=" + paramsObject.sortOrder + "&pageSize=" + 10000, "_blank"); // change hardcoded
		return;
	},

	getEmployeeWorkedByStateList : function() {
		var me = this;
		var currentForm = me.lookupReference('empWorkedByStateForm').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var employeeWorkedByStateListStore = me.getStore('employeeWorkedByStateList');
		var eorEmployeeId = currentForm.eorEmployeeId;
		if (eorEmployeeId == null || eorEmployeeId == '') {
			Helper.showMessage("Error", "You must enter an SSN.", Ext.MessageBox.ERROR);
		} else {
			if (eorId > 0) {
				employeeWorkedByStateListStore.getProxy().setExtraParams({
					'eorEmployeeId' : currentForm.eorEmployeeId,
					'officeId' : currentForm.officeId,
					'searchState' : currentForm.state ? currentForm.state : null,
					'allCheckDates' : currentForm.isCheckDate ? 1 : 0,
					'allWorkDates' : currentForm.isWorkStartDate ? 1 : 0,
					'workDateFrom' : currentForm.workDateFrom ? currentForm.workDateFrom : null,
					'workDateTo' : currentForm.workDateTo ? currentForm.workDateTo : null,
					'checkDateFrom' : currentForm.fromCheckDate ? currentForm.fromCheckDate : null,
					'checkDateTo' : currentForm.toCheckDate ? currentForm.toCheckDate : null,
					'consolidateBy' : currentForm.showTotals == 'showDailyTotal' ? 1 : 2,
					'weekStartDay' : currentForm.endOfWeek == 'sunday' ? 2 : 1
				});
				employeeWorkedByStateListStore.load(function(records, operation, success) {
					if (success) {
						var employeeSearchView = Ext.ComponentQuery.query('eorEmployeeSearchWindow')[0];
						if (employeeSearchView != undefined) {
							employeeSearchView.destroy();
						}
						Ext.MessageBox.hide();
						var result = Ext.decode(operation._response.responseText);
						me.lookupReference('dspTotalUnits').setValue(result.totalsData.payUnits);
						me.lookupReference('dspGross').setValue(result.totalsData.grossAmount);
						me.lookupReference('dspTotalDays').setValue(result.totalsData.workDays);
						me.lookupReference('dspTaxable').setValue(result.totalsData.taxableGross);
						me.lookupReference('dspNonTaxable').setValue(result.totalsData.nonTaxableGross);
					}
				});
			} else {
				employeeWorkedByStateListStore.removeAll();
			}
		}
	},

	onEmpSearchComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var empSearch = cmb.getValue();
		if (empSearch == 'SSN') {
			me.lookupReference('txtSSN').show();
			me.lookupReference('txtEmployee').hide();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('customerNumCombo').hide();
			me.lookupReference('txtSSN').reset();
		} else if (empSearch == 'SSN4LastName') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('customerNumCombo').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSearch == 'Names') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('customerNumCombo').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSearch == 'Phone' || empSearch == 'Corp' || empSearch == 'CorpFedId' || empSearch == 'AlternateEmployeeID') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('customerNumCombo').hide();
			me.lookupReference('txtEmployee').reset();
		} else if (empSearch == 'ClientEmployeeID') {
			me.lookupReference('txtEmployee').show();
			me.lookupReference('customerNumCombo').show();
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('customerNumCombo').reset();
		}
	},

	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.loadEorEmployeeList();
		}
	},

	loadEorEmployeeList : function() {
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		var customerNumCombo = searchType == 'ClientEmployeeID' ? me.lookupReference('customerNumCombo') : "";
		var params = {
			'eorId' : eorId,
			'searchType' : searchType,
			'searchBy' : '',
			'clientId' : clientId
		};
		if (employeeSearchCombo.getRawValue().trim().length < 0) {
			Helper.showMessage('Info', "At least one parameter must be selected.", null, Ext.MessageBox.INFO);
			return false;
		}
		if (searchType == "SSN") {
			var ssn = me.lookupReference('txtSSN').getValue();
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{9}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
				return;
			}
			params.searchBy = ssn;
			me.getEorEmployeeList(params);
		} else if (searchType == "AlternateEmployeeID") {
			var alternateEmployeeID = me.lookupReference('txtEmployee').getValue();
			params.searchBy = alternateEmployeeID;
			me.getEorEmployeeList(params);
		} else if (searchType == "SSN4LastName") {
			var ssn = me.lookupReference('txtEmployee').getValue();
			var lastName = me.lookupReference('txtEmployee1').getValue();
			lastName = lastName.replace(/'/g, "''");
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{4}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
				return;
			}
			params.searchBy = ssn + '' + lastName;
			me.getEorEmployeeList(params);// ssn n lastname
		} else if (searchType == "Phone") {
			var phone = me.lookupReference('txtEmployee').getValue();
			params.searchBy = phone;
			me.getEorEmployeeList(params);
		} else if (searchType == "Corp") {
			var corporation = me.lookupReference('txtEmployee').getValue();
			params.searchBy = corporation;
			me.getEorEmployeeList(params);
		} else if (searchType == "CorpFedId") {
			var corporationFedId = me.lookupReference('txtEmployee').getValue();
			params.searchBy = corporationFedId;
			me.getEorEmployeeList(params);
		} else if (searchType == "ClientEmployeeID") {
			var clientEmployeeID = me.lookupReference('txtEmployee').getValue();
			var clientId = customerNumCombo.getValue();
			if((clientId && clientEmployeeID) == null || (clientId && clientEmployeeID) == ""){
				Helper.showMessage('Invalid Search', "Search must be required for both fields.", null, Ext.MessageBox.INFO);
				return;
			}
			params.searchBy = clientEmployeeID;
			params.clientId = clientId;
			me.getEorEmployeeList(params);
		} else {
			var lastName = me.lookupReference('txtEmployee').getValue();
			var firstName = me.lookupReference('txtEmployee1').getValue();
			lastName = lastName.replace(/'/g, "''");
			firstName = firstName.replace(/'/g, "''");
			params.searchBy = lastName + '#' + firstName;
			me.getEorEmployeeList(params);
		}
	},

	validateEmployee : function() {
		var me = this;
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();

		if (searchType == "SSN") {
			var ssn = me.lookupReference('txtSSN').getValue();
			ssn = ssn.replace(/-/g, "").replace(/_/g, "");
			if ((ssn == null || ssn == "")) {
				Helper.showMessage('Error', "You must enter an SSN.", null, Ext.MessageBox.ERROR);
				return false;
			}
			var regExp = /^\d{9}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
				return false;
			}

		} else if (searchType == "SSN4LastName") {
			var ssn = me.lookupReference('txtEmployee').getValue();
			if ((ssn == null || ssn == "")) {
				Helper.showMessage('Error', "You must enter an SSN.", null, Ext.MessageBox.ERROR);
				return false;
			}
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{4}$/;
			if (!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
				return false;
			}
		} else if (searchType == "Phone" || searchType == "Corp" || searchType == "CorpFedId" || searchType == "AlternateEmployeeID") {
			var param1Value = me.lookupReference('txtEmployee').getValue();
			if ((param1Value == null || param1Value == "")) {
				Helper.showMessage('Error', "You must enter an SSN.", null, Ext.MessageBox.ERROR);
				return false;
			}
		} else if (searchType == "Names") {
			var param1Value = me.lookupReference('txtEmployee').getValue();
			if ((param1Value.trim() == "")) {
				Helper.showMessage('Error', "You must enter an SSN.", null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	},

	getEorEmployeeList : function(params) {
		var me = this;
		var eorEmployeeWorkedSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		var eorEmployeeWorkedSearchViewController = eorEmployeeWorkedSearchWindow.getController();
		Helper.showProgressWin('Loading...', 'Please wait...');
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		eorEmployeeWorkedSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
		if (params.searchType == "SSN") {
			eorEmployeeWorkedSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
		}
		var eorEmployeeWorkedSearchStore = eorEmployeeWorkedSearchViewController.getStore('eorEmpolyeeSearchList');
		eorEmployeeWorkedSearchStore.getProxy().setExtraParams(params);
		eorEmployeeWorkedSearchStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				var selectedRecord = eorEmployeeWorkedSearchStore.getAt(0);
				if (eorEmployeeWorkedSearchStore.getCount() == 0) {
					eorEmployeeWorkedSearchWindow.destroy();
					if (searchType == "SSN") {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtSSN').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "AlternateEmployeeID") {
						Helper.showMessage('No Employee', 'No Employee with this ETC Employee ID ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "SSN4LastName") {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + me.lookupReference('txtEmployee').getValue() + ' and Last Name with ' + me.lookupReference('txtEmployee1').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "Names") {
						Helper.showMessage('No Employee', 'No Employee with this Last Name ' + me.lookupReference('txtEmployee').getValue() + ', First Name with ' + me.lookupReference('txtEmployee1').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "Phone") {
						Helper.showMessage('No Employee', 'No Employee with phone1 like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "Corp") {
						Helper.showMessage('No Employee', 'No Employee with Corp Name like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "CorpFedId") {
						Helper.showMessage('No Employee', 'No Employee with Fed Id like ' + me.lookupReference('txtEmployee').getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "ClientEmployeeID") {
						Helper.showMessage('No Employee', 'No Employee with Alternate ID ' + me.lookupReference('txtEmployee').getValue() + ' and Customer Number Search ' + me.lookupReference('customerNumCombo').lastMutatedValue + '.', null, Ext.MessageBox.ERROR);
					}
				} else if (eorEmployeeWorkedSearchStore.getCount() == 1) {
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						eorEmployeeWorkedSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						eorEmployeeWorkedSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName');
						me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
						me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
						me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
						me.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
						me.getEmployeeWorkedByStateList();
						me.lookupReference('txtSSN').selectText();
					}
				} else {
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						eorEmployeeWorkedSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
						eorEmployeeWorkedSearchViewController.lookupReference('txtSSN').setValue(ssn);
					} else {
						if (params.searchType == "SSN4LastName") {
							eorEmployeeWorkedSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							eorEmployeeWorkedSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
						} else if (params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId" || params.searchType == "AlternateEmployeeID") {
							eorEmployeeWorkedSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
						} else if (params.searchType == "ClientEmployeeID") {
							eorEmployeeWorkedSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							eorEmployeeWorkedSearchViewController.lookupReference('customerNumCombo').setValue(me.lookupReference('customerNumCombo').getValue());
						} else {
							eorEmployeeWorkedSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
							eorEmployeeWorkedSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
						}
					}
				}
			}
		});
		me.lookupReference('empSearchCombo').setValue('SSN');
		// pass parent controller to pop up window
		eorEmployeeWorkedSearchViewController.parentViewController = me;
	},
	
	onEorEmployeeCustomerNumSelect : function(cmb, record, e) {
		var me = this;
		me.loadEorEmployeeList();
	},
	
	onCustomerNumSearch : function(field, e){
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
	    var customerNum = field.getValue();
		
		if(e.getKey() == e.ENTER && customerNum.length >= 4){
		var store = me.getStore('eorEmployeeCustomerNum');
		store.getProxy().setExtraParams({
			'eorId' : eorId,
			'customNum' : customerNum
		});
		store.load(function(records, opertaion, success){
			if(success) {
				field.expand();
			}
		});	
	  }
	}
});
