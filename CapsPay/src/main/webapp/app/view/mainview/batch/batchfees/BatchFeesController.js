/**
 * Batch - BatchFees detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchfees.BatchFeesController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.batch-batchfees-viewctrl',

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.currentForm = me.lookupReference(me.getView().formReference);
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling me mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('batchFeesForm');
		me.currentGrid = me.lookupReference('batchFeesGrid');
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
	populateFeeListBasedOnBatchId : function() {
		var me = this;
		var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var batchFeeListStore = me.getStore('batchFeeList');
		if (batchCmb.getValue()) {
			batchFeeListStore.getProxy().setExtraParams({
				'batchId' : batchCmb.getValue()
			});
			batchFeeListStore.load();
		}
	}
});
