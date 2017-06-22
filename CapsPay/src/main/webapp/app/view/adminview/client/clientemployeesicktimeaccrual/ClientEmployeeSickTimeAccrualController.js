/**
 * Admin's rules - Client Employee Sick Time Accrual view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.client.clientemployeesicktimeaccrual.ClientEmployeeSickTimeAccrualController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.client-clientemployeesicktimeaccrual-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.common.eoremployeesearch.EorEmployeeSearch'],

	initViewModel : function(viewModel) {
		var me = this;
		var clientEmployeeSickTimeAccrualListStore = me.getStore('clientEmployeeSickTimeAccrualList');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		// Populate Client Employee Sick Time Accrual list in grid
		clientEmployeeSickTimeAccrualListStore.getProxy().setExtraParams({
			'clientId' : clientCmb.getValue()
		});
		clientEmployeeSickTimeAccrualListStore.load();
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.currentForm = me.lookupReference('clientEmployeeSickTimeAccrualForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (selectedRecord.get('employeeType') != 'CORP') {
				me.lookupReference('txtEmployeeName').setValue(selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName') + ' / ' + selectedRecord.get('employeeType'));
			} else {
				me.lookupReference('txtEmployeeName').setValue(selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName') + ' / ' + selectedRecord.get('employeeType') + ' - ' + selectedRecord.get('corporationName'));
			}			
			// calling me mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},

	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.onFindEorEmployeeBtnClick();
		}
	},

	onFindEorEmployeeBtnClick : function() {
		var me = this;
		var eorId = Helper.getEorId();
		me.lookupReference('txtEorEmployeeId').setValue();
		me.lookupReference('txtLastName').setValue();
		me.lookupReference('txtFirstName').setValue();
		var ssnField = me.lookupReference('txtSSN');
		var ssn = ssnField.getValue();
		ssn = ssn.replace(/-/g, "");
		var regExp = /^\d{9}$/;
		if (!regExp.test(ssn)) {
			Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
			ssnField.focus();
			return;
		}
		var params = {
			'eorId' : eorId,
			'searchBy' : ssn,
			'searchType' : 'SSN'
		};
		me.getEorEmployeeList(params);
	},

	getEorEmployeeList : function(params) {
		try {
			var me = this;
			var eorEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
			var eorEmployeeSearchViewController = eorEmployeeSearchWindow.getController();
			eorEmployeeSearchViewController.parentViewController = me;
			Helper.showProgressWin('Loading...', 'Please wait...');
			eorEmployeeSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
			if (params.searchType == "SSN") {
				eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
			}
			var eorEmployeeSearchStore = eorEmployeeSearchViewController.getStore('eorEmpolyeeSearchList');
			eorEmployeeSearchStore.getProxy().setExtraParams(params);
			eorEmployeeSearchStore.load(function(records, operation, success) {
				if (success) {
					var txtSSN = me.lookupReference('txtSSN');
					Ext.MessageBox.hide();
					var selectedRecord = eorEmployeeSearchStore.getAt(0);
					var ssn = txtSSN.getValue();
					ssn = ssn.replace(/-/g, "");
					if (eorEmployeeSearchStore.getCount() == 0) {
						eorEmployeeSearchWindow.destroy();
						Helper.showMessage('No Employee', 'No Employee with this SSN ' + txtSSN.getValue() + '.', null, Ext.MessageBox.ERROR);
					} else if (eorEmployeeSearchStore.getCount() == 1) {
						if (selectedRecord.get('ssn') != ssn) {
							eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
							eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
						} else {
							me.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
							me.lookupReference('txtLastName').setValue(selectedRecord.get('lastName'));
							me.lookupReference('txtFirstName').setValue(selectedRecord.get('firstName'));
							me.lookupReference('txtEmployeeType').setValue(selectedRecord.get('employeeType'));
							if (selectedRecord.get('employeeTypeId') != null && selectedRecord.get('employeeTypeId') == 2) {
								me.lookupReference('txtCorpName').setValue(selectedRecord.get('corporationName'));
								me.lookupReference('txtEmployeeName').setValue(selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName') + ' / ' + selectedRecord.get('employeeType') + ' - ' + selectedRecord.get('corporationName'));
							} else {
								me.lookupReference('txtEmployeeName').setValue(selectedRecord.get('lastName') + ', ' + selectedRecord.get('firstName') + ' / ' + selectedRecord.get('employeeType'));
							}
							// close the window
							eorEmployeeSearchWindow.destroy();
							txtSSN.focus(false, 10);
						}
					} else {
						if (selectedRecord.get('ssn') != ssn) {
							eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
							eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
						}
					}
				}
			});
		} catch (e) {
			Ext.log.error(this.$className + ': Unhandled Exception: ', e.description || e.message);
			throw e;
		}
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientEmployeeSickTimeAccrualForm');
		me.currentGrid = me.lookupReference('clientEmployeeSickTimeAccrualGrid');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.ruleName = me.lookupReference('sickTimeAccrualRuleName').getRawValue();
		formFieldValues.clientId = clientCmb.getValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.currentForm.isValid() && me.isValidContent()) {
			if (formFieldValues.clientSickTimeAccrualRuleId != null && formFieldValues.clientSickTimeAccrualRuleId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	isValidContent : function() {
		var me = this;
		var txtEorEmployeeId = me.lookupReference('txtEorEmployeeId').getValue();
		if (Ext.isEmpty(txtEorEmployeeId)) {
			Helper.showMessage('Invalid Search', "Please Search with valid SSN.", null, Ext.MessageBox.ERROR);
			me.lookupReference('txtSSN').focus();
			return false;
		}
		
		var gridListStore = me.lookupReference('clientEmployeeSickTimeAccrualGrid').getStore();
		var recordCount = gridListStore.getCount();
		for (var i = 0; i < recordCount; i++ ) {
			var record = gridListStore.data.items[i];
			if ((me.lookupReference('sickTimeAccrualRuleName').getValue() == record.get('sickTimeAccrualRuleId')) && (txtEorEmployeeId == record.get('eorEmployeeId')) && (me.lookupReference('clientEmployeeSickTimeAccrualId').getValue() != record.get('clientEmployeeSickTimeAccrualId'))) {
				Helper.showMessage('Error', 'SSN ' + me.lookupReference('txtSSN').getValue() +' cannot have duplicate sick time.', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	}

});
