/**
 * Batch - BatchFee detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchfee.BatchFeeController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.batch-batchfee-viewctrl',
	populateFeeListBasedOnBatchId : function() {
		var me = this;
		var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var batchFeeListStore = me.getStore('batchFeeList');
		if (batchCmb.getValue()) {
			batchFeeListStore.getProxy().setExtraParams({
				'batchId' : batchCmb.getValue()
			});
			batchFeeListStore.load();
			me.getBatchStatus();
		}
		Helper.setTrackingKeys(me);
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
		if (selectedRecord != undefined) {
			me.currentForm = me.lookupReference(me.getView().formReference);
			me.currentForm.loadRecord(selectedRecord);
			if(selectedRecord.get('batchStatus') == 'Open') {
				saveBtn.setDisabled(false);
				deleteBtn.setDisabled(false);
			} else {
				saveBtn.setDisabled(true);
				deleteBtn.setDisabled(true);
			}
		}
	},
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('batchFeeForm');
		me.currentGrid = me.lookupReference('batchFeeGrid');
		var batchHeaderCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.batchId = batchHeaderCmb.getValue();

		if (me.lookupReference('feeTypeCombo').getSelectedRecord()) {
			formFieldValues.feeType = me.lookupReference('feeTypeCombo').getSelectedRecord().get('feeType');
		}
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.batchFeeId != null && formFieldValues.batchFeeId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	getBatchStatus : function() {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
		var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		
		Ext.Ajax.request({
			url : 'batchDeductionController/getBatchStatusById',
			timeout: 120000, //120 seconds
			method : 'GET',
			params : {
				'batchId' : batchCmb.getValue()
			},
			//jsonData : formValues,
			success : function(response) {
				try {
					if (response.responseText.length > 0) {
						if (response.responseText == 'Open') {
							saveBtn.setDisabled(false);
							deleteBtn.setDisabled(false);
						} else {
							saveBtn.setDisabled(true);
							deleteBtn.setDisabled(true);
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
