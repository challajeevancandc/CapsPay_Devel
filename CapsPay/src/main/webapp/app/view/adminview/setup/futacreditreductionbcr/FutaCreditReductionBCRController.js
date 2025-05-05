/**
 * Admin's setup - Futa Credit Reduction BCR detail view controller
 * 
 * @author Shaun
 */

Ext.define('CapsPay.view.adminview.setup.futacreditreductionbcr.FutaCreditReductionBCRController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-futacreditreductionbcr-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	onSaveBtnClick : function(btn) {
		var me = this;
		this.currentForm = me.lookupReference('futaCreditReductionBCRForm');
		this.currentGrid = me.lookupReference('futaCreditReductionBCRGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.updateUser = Helper.getLoginUserId();
		formFieldValues.deleted = 0;
		me.showProgressWindow('Saving, please wait...', 'Saving...');
		if (me.currentForm.isValid()) {
			me.crudForBCR(formFieldValues);
		}
	 },

	// Clearing the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('futaCreditReductionBCRForm'));
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('futaCreditReductionBCRGrid'), me.lookupReference('futaCreditReductionBCRForm'));
	},

	// Deleting the record
	onDeleteBtnClick : function(btn) {
		var me = this;
		this.currentForm = me.lookupReference('futaCreditReductionBCRForm');
		this.currentGrid = me.lookupReference('futaCreditReductionBCRGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.updateUser = Helper.getLoginUserId();
		formFieldValues.deleted = 1;
		me.showProgressWindow('Deleting, please wait...', 'Deleting...');
		me.crudForBCR(formFieldValues);
	},

	crudForBCR : function(formFieldValues) {
		var me = this;
		debugger;
		Ext.Ajax.request({
			url: 'futaCreditReductionController/saveOrUpdateFutaCreditReductionBCR',
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formFieldValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					Ext.MessageBox.hide();
					if (record.message != null && record.message != '') {
						Helper.showMessage('Error', record.message, null, Ext.MessageBox.ERROR);
						return;
					}
					me.onRefreshBtnClick();
				} catch(ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	}
});
