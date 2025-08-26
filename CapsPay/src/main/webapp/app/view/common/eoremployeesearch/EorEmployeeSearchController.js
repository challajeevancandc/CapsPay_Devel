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
		
		if (empSearch == 'SSN') {
			txtSSN.show();
			txtEmployee.hide();
			txtEmployee1.hide();
			txtSSN.reset();
			me.onFocusAfterEmpSearch(txtSSN);
		} else if (empSearch == 'SSN4LastName' || empSearch == 'Names') {
			txtSSN.hide();
			txtEmployee.show();
			txtEmployee1.show();
			txtEmployee.reset();
			txtEmployee1.reset();
			me.onFocusAfterEmpSearch(txtEmployee);
		} else if (empSearch == 'Phone' || empSearch == 'Corp' || empSearch == 'CorpFedId' || empSearch == 'ETCEmployeeID' || empSearch == 'clientEmployeeAlternateID') {
			txtSSN.hide();
			txtEmployee.show();
			txtEmployee1.hide();
			txtEmployee.reset();
			me.onFocusAfterEmpSearch(txtEmployee);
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
						var currentCorporation = selectedRecord.get('corporationName') + ' : ' + selectedRecord.get('fedId');
						me.parentViewController.lookupReference('dspCurrentCorporation').setValue(currentCorporation);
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
		var clientId = Helper.getClientId();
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
		if(searchType == 'clientEmployeeAlternateID') {
			var clientEmployeeAlternateID = me.lookupReference('txtEmployee').getValue();
			if(clientEmployeeAlternateID == null || clientEmployeeAlternateID.trim() == '') {
				Helper.showMessage('Info', "A valid Alternate ID is required.", null, Ext.MessageBox.INFO);
				return false;
			}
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
		} else if (searchType == "ETCEmployeeID") {
			var alternateEmployeeID = me.lookupReference('txtEmployee').getValue();
			params.searchBy = alternateEmployeeID;
			me.getEorEmployeeList(params);
		} else if (searchType == "clientEmployeeAlternateID") {
			var clientEmployeeAlternateID = me.lookupReference('txtEmployee').getValue();
			params.searchBy = clientEmployeeAlternateID;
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
				var selectedRecord = employeeSearchStore.getAt(0);
				for(var i=0; i<employeeSearchStore.getCount(); i++) {
					if(employeeSearchStore.getAt(i).get('clientEmployeeAlternateID') == null || employeeSearchStore.getAt(i).get('clientEmployeeAlternateID') == 0) {
						var index = employeeSearchStore.findBy(function (record, id) {
							return record.get('eorEmployeeId') == employeeSearchStore.getAt(i).get('eorEmployeeId');
						});
						if (index >= 0) {
							employeeSearchStore.getAt(index).data.clientEmployeeAlternateID = '';
							employeeSearchStore.getAt(index).commit();
						}
					}
				}
				if (employeeSearchStore.getCount() == 0) {
					if (searchType == "SSN") {
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + txtSSN.getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (searchType == "ETCEmployeeID") {
						Helper.showMessage('No Employee', 'No Employee with this Alternate Employee ID ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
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
					}else if (searchType == "clientEmployeeAlternateID") {
						Helper.showMessage('No Employee', 'No Employee with Client Employee Alternate ID like ' + txtEmployee.getValue() + '.', null, Ext.MessageBox.ERROR);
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
	}
});