/**
 * Timecard deduction view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.deduction.DeductionController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-deduction-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow'],
	timecardController : null,
	timecardHeaderId : null,
	defaultDeductionDate : null,
	batchStatus : null,
	
	onDeductionViewRender : function() {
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
		/*if (me.timecardController.isOpen(me.batchStatus)) {
			me.lookupReference('clearButton').enable();
			me.lookupReference('saveButton').enable();
		}
		else {
			me.lookupReference('clearButton').disable();
			me.lookupReference('saveButton').disable();
		}*/
		me.lookupReference('deleteButton').disable();
		
		if (me.defaultDeductionDate != null) {
			me.lookupReference('deductionDateField').setValue(me.defaultDeductionDate);
		}
		me.lookupReference('deductionTypeCombo').show();
		me.lookupReference('deductionTypeCombo').enable();
		Helper.setTrackingKeys(me);
	},
	onVendorNumberChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue.length <= 0) {
			me.lookupReference('txtVendorName').setValue('');
			me.lookupReference('txtVendorId').setValue('');
			me.lookupReference('txtVendorNumber').setValue('');
		}
	},
	onDeductionTypeSelect : function(combo, record) {
		var me = this;
		me.lookupReference('dspDescription').setValue(record.get('description'));
		if(record.get('isBillableDeduction') == 1) {
			me.lookupReference('billableDeduction').setValue('Yes');
			me.lookupReference('trackingKeysFieldSet').show();
			Helper.setTrackingKeys(me);
		} else {
			me.lookupReference('billableDeduction').setValue('No');
			me.lookupReference('trackingKeysFieldSet').hide();
		}
	},
	
	onZeroNetChange : function(field, newVal, oldVal) {
		var me = this;
		if(me.lookupReference('zeroNetCheckBox').getValue()) {
			me.lookupReference('calculatedOnCombo').setValue('F');
			me.lookupReference('calculatedOnCombo').disable();
			me.lookupReference('calculateByCombo').setValue('F');
			me.lookupReference('calculateByCombo').disable();
			me.lookupReference('rateField').setValue('0.00');
			me.lookupReference('rateField').disable();
			me.lookupReference('amountField').setValue('0.00');
		} else {
			me.lookupReference('rateField').enable();
			me.lookupReference('calculatedOnCombo').enable();
			if(me.lookupReference('calculatedOnCombo').getValue() == 'F') {
				me.lookupReference('calculateByCombo').setValue('F');			
				me.lookupReference('calculateByCombo').disable();
			} else {
				me.lookupReference('calculateByCombo').enable();
			}
		}
	},
	
	onCalculateOnSelect : function(combo, record) {	
		var me = this;
		if(combo.getValue() == "F" || me.lookupReference('zeroNetCheckBox').getValue()) {
			me.lookupReference('calculateByCombo').setValue('F');
			me.lookupReference('calculateByCombo').disable();
		} else {
			me.lookupReference('calculateByCombo').enable();
		}
	},
	
	onDeductionSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		me.currentForm = me.lookupReference('timecardDeductionForm');
		if(selectedRecord != undefined) {
			if(((selectedRecord.get('contractUnionDeductionId') != null && selectedRecord.get('contractUnionDeductionId') > 0) ||
					(selectedRecord.get('contractUnionDeductionId') != null && selectedRecord.get('contractUnionDeductionId') > 0)) && (selectedRecord.get('batchType').toLowerCase() != 'adjustment')
			) {
				me.lookupReference('calculatedOnCombo').disable();
			} else {
				me.lookupReference('calculatedOnCombo').enable();
			}
			if (selectedRecord.get('isBillableDeduction') == 1) {
				me.lookupReference('trackingKeysFieldSet').show();
				Helper.setTrackingKeys(me);
			} else {
				me.lookupReference('trackingKeysFieldSet').hide();
			}
			if(selectedRecord.get('contractUnionDeductionId') != null && selectedRecord.get('contractUnionDeductionId') > 0 && selectedRecord.get('batchType').toLowerCase() != 'adjustment') {
				me.lookupReference('saveButton').disable();
				me.lookupReference('deleteButton').disable();
			} else {	
				if(me.timecardController.isOpen(me.batchStatus)) {
					me.lookupReference('saveButton').enable();
					me.lookupReference('deleteButton').enable();
				} else{
					me.lookupReference('saveButton').disable();
					me.lookupReference('deleteButton').disable();
				}
			}
			me.currentForm.loadRecord(selectedRecord);
			if(selectedRecord.get('isBillableDeduction') == 1) {
				me.lookupReference('billableDeduction').setValue(selectedRecord.get('isBillableDeduction') == 1 ? 'Yes' : 'No');
			}
		} else {
			me.lookupReference('deleteButton').disable();
		}
	},
	
			
	onClearBtnClick : function(btn) {
		var me = this;
		if(me.timecardController.isOpen(me.batchStatus)) {
			me.lookupReference('saveButton').enable();
			me.lookupReference('deleteButton').enable();
			me.lookupReference('timecardDeductionForm').reset();
		} else{
			me.lookupReference('saveButton').disable();
			me.lookupReference('deleteButton').disable();
		}
	},
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardDeductionForm');
		me.currentGrid = me.lookupReference('deductionWindowGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.timecardHeaderId = me.timecardHeaderId;
		if (me.currentForm.isValid()) {
			if (formFieldValues.timecardDeductionId != null && formFieldValues.timecardDeductionId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false);
			}	
		}
//		me.getDeductionList(me.timecardHeaderId);
	},
	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardDeductionForm');
		me.currentGrid = me.lookupReference('deductionWindowGrid');
		var formFieldValues = me.currentForm.getValues();
		if (me.lookupReference('deductionWindowGrid').getSelectionModel().getSelection()[0] != undefined) {
			var selectedRecord  = me.lookupReference('deductionWindowGrid').getSelectionModel().getSelection()[0].data;
			if(selectedRecord.isOneTimeDeduction == 1) {
				if (!currentForm.isValid()) {
					return;
				}
				formFieldValues.deleted = 1;
				formFieldValues.timecardHeaderId = me.timecardHeaderId;
				this.showConfirmation('Are you sure you want to delete this row?', 'Confirm', Helper.DELETE_OPERATION, currentGrid, currentForm, formFieldValues, false);
				/*if (me.currentForm.isValid()) {
					me.deleteFormDetails(me.currentGrid, me.currentForm, formFieldValues);
				}
				me.lookupReference('deleteButton').disable();
				me.lookupReference('timecardDeductionForm').reset();
				me.getDeductionList(me.timecardHeaderId);*/
			} else {
				Helper.showMessage('Information', "You can only delete One-Time Deductions on this screen, use the 'Not Taken' Checkbox to disable a regular Deduction for this Timecard", null, Ext.MessageBox.INFO);
			}
		} 
	},
	onRefreshListBtnClick : function(btn) {
		var me= this;
		me.lookupReference('deleteButton').disable();
		me.lookupReference('timecardDeductionForm').reset();
		me.getDeductionList(me.timecardHeaderId);
	},
	onCloseBtnClick : function(btn) {
		var me= this;
		me.getView().destroy();
	},
	onDeductionTypeLoad : function(deductionTypeStore) {
		var me = this;
		if(deductionTypeStore.getCount() > 0) {
			var selectedRecord = deductionTypeStore.getAt(0);
			var deductionTypeCombo = me.lookupReference('deductionTypeCombo');
			deductionTypeCombo.select(selectedRecord);
			deductionTypeCombo.fireEvent('select',deductionTypeCombo,selectedRecord);
		}
	},
	getDeductionList : function(timecardHeaderId) {
		var me = this;
		if(timecardHeaderId != null && timecardHeaderId >= 0) {
			var deductionListStore = me.getStore('timecardDeductionList');
			deductionListStore.getProxy().setExtraParams({
				'timecardHeaderId' : timecardHeaderId
			});
			
			deductionListStore.load();
		}
		
	},
	onVendorEnter : function(field, e) {
		var me = this;
		if(e.getKey() == e.ENTER || e.getKey() == e.TAB) {
			//open vendor name search window
			me.openVendorSearchWindow();
		}
	},
	onFindVendorBtnClick : function(btn) {
		//open vendor name search window
		var me = this;
		me.openVendorSearchWindow();
	},
	
	openVendorSearchWindow : function() {
		var me = this ;
		var vendorSearchWindow = Ext.create('CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow');
    	var vendorSearchViewController = vendorSearchWindow.getController();
		if(me.lookupReference('txtVendorNumber').getValue()){
			if(me.lookupReference('txtVendorNumber').getValue().trim() != '') {
				vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference('txtVendorNumber').getValue());
				var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
				vendorSearchStore.getProxy().setExtraParams({
					'eorId' : sessionStorage.getItem("tc_eorId"),
					'vendorNumber' : me.lookupReference('txtVendorNumber').getValue().trim()
				});
				vendorSearchStore.load(function(records,operation,success) {
					if(success){
						if(vendorSearchStore.getCount() == 0){
							Helper.showMessage('Error','No Vendors found for this criteria.',null,Ext.MessageBox.ERROR);
						}
					}
				});
			}
		}
    	// pass parent controller to pop up window
		vendorSearchViewController.parentViewController = me;
	}
	
});