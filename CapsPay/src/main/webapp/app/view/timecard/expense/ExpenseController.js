/**
 * Timecard Expense view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.expense.ExpenseController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-expense-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	//requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow'],
	crewTimecardController : null,
	timecardHeaderId : null,
	defaultExpenseDate : null,
	batchStatus : null,
	
	onExpenseViewRender : function() {
		var me = this;
		if(!Helper.isInternalUser()) {
			me.lookupReference('clientProdjobNumberCombo').hide();
		} else {
			me.lookupReference('clientProdjobNumberCombo').show();
			var clientProdJobNumberStore = me.getStore('clientProdJobNumberComboList');
			clientProdJobNumberStore.getProxy().setExtraParams({
				'clientId' : Helper.getClientId(),
				'projectId' :  Helper.getProjectId(),
				'batchId' : Helper.getBatchId()
			});
			clientProdJobNumberStore.load(function(records, operation,success){
				if(success) {
					if(me.lookupReference('clientProdjobNumberCombo').getStore().getCount() <= 0) {
						me.lookupReference('clientProdjobNumberCombo').hide();
					}
				}
			});
		}
		Helper.setTrackingKeys(me);
		//load location combo
		me.loadWorkLocations();
		//load expense combo
		me.loadExpenseDefinitions();
		me.lookupReference('deleteButton').disable();
	},
	
	onExpenseRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if(selectedRecord != undefined) {
			me.lookupReference('timecardExpenseForm').loadRecord(selectedRecord);
			me.lookupReference('deleteButton').enable();
		}
	},
	
	loadWorkLocations : function() {
		var me = this;
		var workLocationStore = me.getStore('loactionComboList');
		workLocationStore.getProxy().setExtraParams({
			'projectId' : Helper.getProjectId(),
			'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0 // that is based upon external user
		});
		workLocationStore.load(function(records, operation, success){
			if(success) {
				var workLocationCombo = me.lookupReference('locationCombo');
				if(workLocationStore.getCount() == 1) {
					var selectedRecord = workLocationStore.getAt(0);
					workLocationCombo.select(selectedRecord);
					workLocationCombo.fireEvent('select',workLocationCombo,selectedRecord);
				} else {
					//set default value of location combo
					var locationId = me.crewTimecardController.lookupReference('workLocationCombo').getValue();
					if(locationId != null) {
						workLocationCombo.setValue(locationId);
					}
				}
			}
		});
	},
	
	loadExpenseDefinitions : function() {
		var me = this;
		var expenseComboStore = me.getStore('expenseComboList');
		expenseComboStore.getProxy().setExtraParams({
			'isOtherExpenseOnly' : 0
		});
		expenseComboStore.load(function(records, operation, success) {
			if(expenseComboStore.getCount() > 0 && success) {
				var selectedRecord = expenseComboStore.getAt(0);
				var expenseCombo = me.lookupReference('expenseCombo');
				expenseCombo.select(selectedRecord);
				expenseCombo.fireEvent('select',expenseCombo,selectedRecord);
			}
		});
	},
	
	onExpenseSelect : function(combo, record) {
		var me = this;
		me.getContractExpenseScaleRate();
		if(record.get('isShowLocation') == 1) {
			me.lookupReference('expenseLocationField').show();
			if(me.lookupReference('locationCombo').getSelectedRecord())
				me.lookupReference('expenseLocationField').setValue(me.lookupReference('locationCombo').getSelectedRecord().get('locationName'));
		} else {
			me.lookupReference('expenseLocationField').hide();
		}
	},
	
	onExpenseRateEnter : function(field, e) {
		var me = this;
		 if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
			 me.computeTotal();
		 }
	},
	
	// Compute total.
	computeTotal : function() {
		var me = this;
		var expenseQuantity = parseFloat(me.lookupReference('expenseQuantityField').getValue());
		var expenseRate = parseFloat(me.lookupReference('expenseRateField').getValue());
		var expenseTaxable = parseFloat(me.lookupReference('expenseTaxableField').getValue());
		if(expenseQuantity > 0 && expenseRate > 0 && expenseTaxable <= 0) {
			//entered qty and rate, not total, so calc total
			var expenseTaxable = expenseQuantity*expenseRate*100.000;
			me.lookupReference('expenseTaxableField').setValue(expenseTaxable/100);
		}
	},
	
	getContractExpenseScaleRate : function() {
		var me = this;
		var params = {
				'expenseDefinitionId' : me.lookupReference('expenseCombo').getValue(),
				'contractId' : Helper.getCurrentProjectData().contractId
		};
		var storeObject = Helper.getStoreObject("expenseController/getContractExpenseScaleRate", 'CapsPay.model.timecard.CrewTimecard', params, false);
		storeObject.load(function(records, operation, success) {
			if(success) {
				if(operation._response.responseText != "") {
					var scaleRate = Ext.decode(operation._response.responseText);
					if(scaleRate != null && scaleRate.length != 0) {
						me.lookupReference('expenseRateField').setValue(scaleRate);
					}
				}
				
			}
		});
	},
			
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetToDefaults();
	},
	
	resetToDefaults : function() {
		var me = this;
		//set default value of location combo
		if(me.crewTimecardController.lookupReference('workLocationCombo')) {
			var locationId = me.crewTimecardController.lookupReference('workLocationCombo').getValue();
			if(locationId != null) {
				me.lookupReference('locationCombo').setValue(locationId);
			}
		}
		//set default expense date 
		me.lookupReference('expenseDateField').setValue(me.defaultExpenseDate);
		
		if(me.crewTimecardController.isOpen(me.batchStatus)) {
			me.lookupReference('saveButton').enable();
			me.lookupReference('deleteButton').enable();
		} else{
			me.lookupReference('saveButton').disable();
			me.lookupReference('deleteButton').disable();
		}
	},
	
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardExpenseForm');
		me.currentGrid = me.lookupReference('timecardExpenseGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.deleted = 0;
		formFieldValues.expenseName = me.lookupReference('expenseCombo').getRawValue();
		formFieldValues.timecardHeaderId = me.timecardHeaderId;
		if(me.lookupReference('locationCombo').getSelectedRecord()) {
			formFieldValues.projectLocationId = me.lookupReference('locationCombo').getSelectedRecord().get('projectLocationId');	
		}
		var trackingKeyData = Helper.getCurrentTrackingKeyData();
		if(trackingKeyData.tk1Allow == 1) {
			formFieldValues.tk1Allow = 1;
		} else {
			formFieldValues.tk1Allow = 0;
		}
		
		if(me.lookupReference('expenseCombo').getSelectedRecord()) {
			formFieldValues.expenseCode = me.lookupReference('expenseCombo').getSelectedRecord().get('expenseCode');
		}
		
		if (me.currentForm.isValid()) {
			me.lookupReference('deleteButton').disable();
			if (formFieldValues.timecardExpenseId != null && formFieldValues.timecardExpenseId != '') { // update the record
				me.showProgressWindow('Updating, please wait...', 'Updating...');
				me.submitFormDetails(Helper.CREATE_OPERATION, me.currentGrid, me.currentForm, formFieldValues);
			} else { // new record saving
				me.showProgressWindow('Saving, please wait...', 'Saving...');
				me.submitFormDetails(Helper.CREATE_OPERATION, me.currentGrid, me.currentForm, formFieldValues);
			}	
		}
		//me.getExpenseList(me.timecardHeaderId);
	},
	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardExpenseForm');
		me.currentGrid = me.lookupReference('timecardExpenseGrid');
		var selectedRecord  = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.deleted = 1;
		selectedRecord.updateDatetime = null;
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					//submiting the record
					me.submitFormDetails(Helper.DELETE_OPERATION, me.currentGrid, me.currentForm, selectedRecord);
				} else {
					return;
				}
			}

		});
	},
	
	onRefreshListBtnClick : function(btn) {
		var me= this;
		me.lookupReference('timecardExpenseForm').reset();
		me.resetToDefaults();
		me.lookupReference('deleteButton').disable();
		me.getExpenseList(me.timecardHeaderId);
	},
	
	onCloseBtnClick : function(btn) {
		var me= this;
		me.getView().destroy();
	},
	
	getExpenseList : function(timecardHeaderId) {
		var me = this;
		if(timecardHeaderId != null && timecardHeaderId >= 0) {
			var expenseListStore = me.getStore('timecardExpenseList');
			expenseListStore.getProxy().setExtraParams({
				'timecardHeaderId' : timecardHeaderId,
				'isOtherExpenseOnly' : 0
			});
			expenseListStore.load();
		}
		
	},
	/*function is called to save/delete/update/duplicate the form */
	submitFormDetails : function(operation, currentGrid, currentForm, formValues) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		//Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.request({
			url : currentForm.url,
			timeout: 120000, //120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						if(record.message != null && record.message != "") {
							Helper.showMessage('Error', record.message, null, Ext.MessageBox.ERROR);
						} else {
							if(currentGrid.modelName != undefined ) {
								var modelObj = Ext.create(currentGrid.modelName);
								// copy all record data to model object
								Ext.apply(modelObj.data,record);
								var uniqueFieldNameToSearch = modelObj.getIdProperty();
								var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
								me.updateStoreRecord(operation, record, currentGrid, currentForm,uniqueFieldNameToSearch,uniqueValueToSearch);
								me.resetToDefaults();
								me.lookupReference('deleteButton').disable();
							}
							else{
								//Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
					}
				} catch (ex) {
					//Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	}
});