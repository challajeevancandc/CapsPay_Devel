/**
 * Eor Employee Search view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.common.eoremployeesearch.EorEmployeeSearchController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eoremployeesearch-viewctrl',

	parentViewController : null,
	isTargetSsn : false,

	onEmpSearchComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var empSearch = cmb.getValue();
		var txtSSN = me.lookupReference('txtSSN');
		var txtEmployee = me.lookupReference('txtEmployee');
		var txtEmployee1 = me.lookupReference('txtEmployee1');
		var customerNumCombo = me.lookupReference('customerNumCombo');
		if (empSearch == 'SSN') {
			txtSSN.show();
			txtEmployee.hide();
			customerNumCombo.hide();
			txtEmployee1.hide();
			txtSSN.reset();
			me.onFocusAfterEmpSearch(txtSSN);
		} else if (empSearch == 'SSN4LastName' || empSearch == 'Names') {
			txtSSN.hide();
			customerNumCombo.hide();
			txtEmployee.show();
			txtEmployee1.show();
			txtEmployee.reset();
			txtEmployee1.reset();
			me.onFocusAfterEmpSearch(txtEmployee);
		} else if (empSearch == 'Phone' || empSearch == 'Corp' || empSearch == 'CorpFedId' || empSearch == 'AlternateEmployeeID') {
			txtSSN.hide();
			txtEmployee.show();
			txtEmployee1.hide();
			customerNumCombo.hide();
			txtEmployee.reset();
			me.onFocusAfterEmpSearch(txtEmployee);
		} else if (empSearch == 'ClientEmployeeID') {
			txtEmployee.show();
			customerNumCombo.show();
			txtSSN.hide();
			txtEmployee1.hide();
			txtEmployee.reset();
			txtEmployee1.reset();
			customerNumCombo.reset();
		}
	},

	onFocusAfterEmpSearch : function(txtfield) {
		var me = this;
		Ext.Function.defer(function(){
			txtfield.focus();
		}, 100);
	},

	onSubmitBtnClick : function() {
		var me = this;
		me.loadEorEmployeeList();
		/*
		 * var employeeSearchStore = me.getStore('eorEmpolyeeSearchList'); employeeSearchStore.getProxy().setExtraParams({}); employeeSearchStore.load();
		 */
	},

	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.loadEorEmployeeList();
		}
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			var eorEmployeeId = selectedRecord.get('eorEmployeeId');
			me.parentViewController.eorEmployeeId = eorEmployeeId;
			if (me.parentViewController.type == 'batch-hourtimecard-viewctrl') { // Hour Timecard
				me.parentViewController.onEmployeeSelect(selectedRecord);
			} else if (me.parentViewController.type == 'crewtimecard-viewctrl') { // Crew timecard
				me.parentViewController.getCrewTimecardDefaultsSettingBySsn(selectedRecord, me.getView());
			} else if (me.parentViewController.type == 'onedaysagtimecard-viewctrl') { // 1DSAG timecard
				me.parentViewController.getSagTimecardDefaultsSettingBySsn(selectedRecord, me.getView());
			} else if (me.parentViewController.type == 'inquiry-employeecheck-viewctrl') { // Employee Check - Inquiry
				me.setDefaultValues(selectedRecord);
				me.parentViewController.getEmployeeCheckList();
			} else if (me.parentViewController.type == 'inquiry-employee-viewctrl') { // Employee - Inquiry
				me.setDefaultValues(selectedRecord);
				/*me.parentViewController.getEmployeeDetails();*/
				me.parentViewController.getClientList(eorEmployeeId);
			} else if (me.parentViewController.type == 'inquiry-payrollhistory-viewctrl') { // Payroll History - Inquiry
				me.setDefaultValues(selectedRecord);
				me.parentViewController.getPayrollHistory();
			} else if (me.parentViewController.type == 'inquiry-employeeworkedbystate-viewctrl') { // Employee Worked By state - Inquiry
				me.setDefaultValues(selectedRecord);
				me.parentViewController.getEmployeeWorkedByStateList();
			} else if (me.parentViewController.type == 'eor-eoremployee-viewctrl') { // Eor Employee
				me.parentViewController.lookupReference('txtSSN').setValue('');
				if (me.parentViewController.lookupReference('txtEorEmployeeId') != null) {
					me.parentViewController.lookupReference('txtEorEmployeeId').setValue(eorEmployeeId);
				}
				var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName') + ' : ' + selectedRecord.get('ssn').substring(0, 3) + '-' + selectedRecord.get('ssn').substring(3, 5) + '-' + selectedRecord.get('ssn').substring(5, 9);
				if (me.parentViewController.lookupReference('dspCurrentEmployee') != null || me.parentViewController.lookupReference('dspCurrentEmployee') != undefined) {
					me.parentViewController.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
					if (selectedRecord.get('employeeTypeId') != null && selectedRecord.get('employeeTypeId') == 2) {
						me.parentViewController.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
					} else {
						me.parentViewController.lookupReference('dspCurrentCorporation').setValue('');
					}
				}
				me.parentViewController.loadEorEmployeeData(selectedRecord);
				me.parentViewController.loadEorEmployeeDataNoteTabList(selectedRecord);
			} else if (me.parentViewController.type == 'eor-voidadjustment-viewctrl') { // void adjustment
				if (me.isTargetSsn == true) {
					// var eorEmployeeId = selectedRecord.get('eorEmployeeId');
					me.parentViewController.lookupReference('txtTargetssn').setValue(selectedRecord.get('ssn'));
					if (me.parentViewController.lookupReference('txtTargetEorEmployeeId') != null) {
						me.parentViewController.lookupReference('txtTargetEorEmployeeId').setValue(eorEmployeeId);
					}
					var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName');
					if (me.parentViewController.lookupReference('dspTargetEmployee') != null || me.parentViewController.lookupReference('dspTargetEmployee') != undefined) {
						me.parentViewController.lookupReference('dspTargetEmployee').setValue(currentEmployee);
						me.parentViewController.lookupReference('dspTargetCorporation').setValue(selectedRecord.get('corporationName'));
					}
				} else {
					me.setDefaultValues(selectedRecord);
					me.parentViewController.getVoidAdjustmentList(selectedRecord);
				}
			} else if (me.parentViewController.type == 'client-clientemployeesicktimeaccrual-viewctrl') { // Client Employee Sick Time
				me.parentViewController.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
				me.parentViewController.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
				me.parentViewController.lookupReference('txtLastName').setValue(selectedRecord.get('lastName'));
				me.parentViewController.lookupReference('txtFirstName').setValue(selectedRecord.get('firstName'));
				me.parentViewController.lookupReference('txtEmployeeType').setValue(selectedRecord.get('employeeType'));
				if (selectedRecord.get('employeeTypeId') != null && selectedRecord.get('employeeTypeId') == 2) {
					me.parentViewController.lookupReference('txtCorpName').setValue(selectedRecord.get('corporationName'));
					me.parentViewController.lookupReference('txtEmployeeName').setValue(selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName') + ' / ' + selectedRecord.get('employeeType') + ' - ' + selectedRecord.get('corporationName'));
				} else {
					me.parentViewController.lookupReference('txtEmployeeName').setValue(selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName') + ' / ' + selectedRecord.get('employeeType'));
				}
			} else if (me.parentViewController.type == 'rules-vacationaccrual-viewctrl') { // Vacation Accrual
				me.parentViewController.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
				me.parentViewController.lookupReference('txtLastName').setValue(selectedRecord.get('lastName'));
				me.parentViewController.lookupReference('txtFirstName').setValue(selectedRecord.get('firstName'));
				me.parentViewController.lookupReference('txtEmployeeType').setValue(selectedRecord.get('employeeType'));
				me.parentViewController.lookupReference('eorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
				me.parentViewController.fetchEmployeeDetails(selectedRecord.get('eorEmployeeId'));
				//me.parentViewController.lookupReference('btnAddToEmployeeList').setDisabled(false);
			} else {
				me.parentViewController.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
				if (me.parentViewController.lookupReference('dspCurrentEmployee') != null) {
					me.parentViewController.lookupReference('txtEorEmployeeId').setValue(eorEmployeeId);
				}
				var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName');
				if (me.parentViewController.lookupReference('dspCurrentEmployee') != null || me.parentViewController.lookupReference('dspCurrentEmployee') != undefined) {
					me.parentViewController.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
					me.parentViewController.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
				}
			}
			// close the window
			me.getView().destroy();
		}
	},

	setDefaultValues : function(selectedRecord) {
		var me = this;
		var eorEmployeeId = selectedRecord.get('eorEmployeeId');
		me.parentViewController.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
		if (me.parentViewController.lookupReference('txtEorEmployeeId') != null) {
			me.parentViewController.lookupReference('txtEorEmployeeId').setValue(eorEmployeeId);
		}
		var currentEmployee = selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName');
		if (me.parentViewController.lookupReference('dspCurrentEmployee') != null || me.parentViewController.lookupReference('dspCurrentEmployee') != undefined) {
			me.parentViewController.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
			me.parentViewController.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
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
			if (!Helper.isClientUser()) {
				me.getEorEmployeeList(params);
			} else if (me.parentViewController.type == 'onedaysagtimecard-viewctrl') {
				me.getEorEmployeeList(params);
			} else {
				me.parentViewController.getExternalEorEmployee(ssn, me.getView());
			}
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
				Helper.showMessage('Invalid Search', "Search requires data in both fields.", null, Ext.MessageBox.INFO);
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

	getEorEmployeeList : function(params) {
		var me = this;
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		// Helper.showProgressWin('Loading...','Please wait...');
		var employeeSearchStore = me.getStore('eorEmpolyeeSearchList');
		employeeSearchStore.getProxy().setExtraParams(params);
		employeeSearchStore.load(function(records, operation, success) {
			// Ext.MessageBox.hide();
			if (success) {
				var txtSSN = me.lookupReference('txtSSN');
				var txtEmployee = me.lookupReference('txtEmployee');
				var txtEmployee1 = me.lookupReference('txtEmployee1');
				var customerNumCombo = me.lookupReference('customerNumCombo');
				var selectedRecord = employeeSearchStore.getAt(0);
				if (employeeSearchStore.getCount() == 0) {
					if (searchType == "SSN") {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + txtSSN.getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "AlternateEmployeeID") {
						Helper.showMessage('No Employee', 'No Employee with this ETC Employee ID ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "SSN4LastName") {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + txtEmployee.getValue() + ' and Last Name with ' + txtEmployee1.getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "Names") {
						Helper.showMessage('No Employee', 'No Employee with this Last Name ' + txtEmployee.getValue() + ', First Name with ' + txtEmployee1.getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "Phone") {
						Helper.showMessage('No Employee', 'No Employee with phone1 like ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "Corp") {
						Helper.showMessage('No Employee', 'No Employee with Corp Name like ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "CorpFedId") {
						Helper.showMessage('No Employee', 'No Employee with Fed Id like ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
					}else if (searchType == "ClientEmployeeID") {
						Helper.showMessage('No Employee', 'No Employee with Alternate ID ' + txtEmployee.getValue() + ' and Customer Number Search ' + customerNumCombo.lastMutatedValue + '.', null, Ext.MessageBox.ERROR);
					} 
				} else if (employeeSearchStore.getCount() == 1) {
					var ssn = txtSSN.getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN' && selectedRecord.get('ssn') != ssn) {
						me.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
					} else {
						if (me.parentViewController.type == 'batch-hourtimecard-viewctrl') { // Hour Timecard
							// close the window
							try {
								me.parentViewController.onEmployeeSelect(selectedRecord);
								me.getView().hide();
							} catch (e) {
								// do nothing
							}
						} else if (me.parentViewController.type == 'crewtimecard-viewctrl') { // Crew timecard
							me.parentViewController.getCrewTimecardDefaultsSettingBySsn(selectedRecord, me.getView());
						} else if (me.parentViewController.type == 'onedaysagtimecard-viewctrl') { // 1DSAG timecard
							me.parentViewController.getSagTimecardDefaultsSettingBySsn(selectedRecord, me.getView());
						} else if (me.parentViewController.type == 'client-clientemployeesicktimeaccrual-viewctrl') { // Client Employee Sick Time
							me.parentViewController.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
							me.parentViewController.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
							me.parentViewController.lookupReference('txtLastName').setValue(selectedRecord.get('lastName'));
							me.parentViewController.lookupReference('txtFirstName').setValue(selectedRecord.get('firstName'));
							me.parentViewController.lookupReference('txtEmployeeType').setValue(selectedRecord.get('employeeType'));
							if (selectedRecord.get('employeeTypeId') != null && selectedRecord.get('employeeTypeId') == 2) {
								me.parentViewController.lookupReference('txtCorpName').setValue(selectedRecord.get('corporationName'));
								me.parentViewController.lookupReference('txtEmployeeName').setValue(selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName') + ' / ' + selectedRecord.get('employeeType') + ' - ' + selectedRecord.get('corporationName'));
							} else {
								me.parentViewController.lookupReference('txtEmployeeName').setValue(selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName') + ' / ' + selectedRecord.get('employeeType'));
							}
							me.getView().destroy();
						}
					}
					me.parentViewController.eorEmployeeId = selectedRecord.get('eorEmployeeId');
				} else {
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (selectedRecord.get('ssn') != ssn) {
						me.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
					}
				}
			}
		});
	},

	getExternalEorEmployee : function(params) {
		var me = this;
		var ssn = me.lookupReference('txtSSN').getValue();
		var eorEmployeeExternalSearchStore = me.getStore('eorEmpolyeeExternalSearchList');
		eorEmployeeExternalSearchStore.getProxy().setExtraParams({
			'eorId' : Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue(),
			'clientId' : Helper.getClientId(),
			'SSCN' : ssn
		});
		eorEmployeeExternalSearchStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if (eorEmployeeExternalSearchStore.getCount() == 0) {
					me.parentViewController.isExternalUser = 1;
					me.parentViewController.lookupReference('ssnField').setValue(ssn);
					me.parentViewController.lookupReference('lastNameField').hide();
					me.parentViewController.lookupReference('lastNameTextField').show();
					me.parentViewController.lookupReference('firstNameField').hide();
					me.parentViewController.lookupReference('firstNameTextField').show();
					me.parentViewController.getCrewTimecardDefaultsSettingByExternalSsn(ssn, me.getView());
				} else if (eorEmployeeExternalSearchStore.getCount() == 1) {
					var selectedRecord = eorEmployeeExternalSearchStore.getAt(0);
					me.parentViewController.isExternalUser = 0;
					me.parentViewController.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
					// populate the defaults for this employee
					me.parentViewController.getCrewTimecardDefaultsSettingBySsn(selectedRecord, me.getView());
				}
			}
		});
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