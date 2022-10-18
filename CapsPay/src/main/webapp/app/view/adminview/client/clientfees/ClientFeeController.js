/**
 * Client - Client Fee detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfees.ClientFeeController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientfee-viewctrl',

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference(me.getView().formReference);
			me.enableButtonsOnRecordSelection(me.currentForm);
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling me mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			//me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientFeeForm');
		me.currentGrid = me.lookupReference('clientFeeGrid');
		var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = clientHeaderCmb.getValue();
		formFieldValues.feeType = me.lookupReference('feeTypeCombo').getSelectedRecord().get('feeType');
		formFieldValues.description = me.lookupReference('feeTypeCombo').getRawValue();
		if (me.currentForm.isValid() && me.isClientFeeValid()) {
			// update the record
			if (formFieldValues.clientFeeId != null && formFieldValues.clientFeeId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	isClientFeeValid : function() {
		var me = this;
		if (me.lookupReference('txtRate').getValue() == null) {
			Helper.showMessage('Error', "You must enter a Rate", null, Ext.MessageBox.INFO);
			return false;
		}
		return true;
	},
	populateFeeListBasedOnClient : function() {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientFeeListStore = me.getStore('clientFeeList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(clientFeeListStore, clientCmb);
	},
	onFeeTypeComboSelect : function(cmb, record, eOpts) {
		var me =this;
		// Getting the current form object
		me.currentForm = me.lookupReference(me.getView().formReference);
		var list = cmb.valueCollection.items;
		if(list[0] != undefined){
			me.currentForm=me.lookupReference('techFeeFlag').setValue(list[0].data.isTechFee);
			me.currentForm=me.lookupReference('txtTechFeeRate').setValue(list[0].data.techFeeRate);
		}		
	}
	
});
