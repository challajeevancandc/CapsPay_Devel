/**
 * Client - Client Billing Contact detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-clientbillingcontactdetail-viewctrl',

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.currentForm = me.lookupReference('clientBillingContactForm');
			me.getStore('stateComboList').filter('iso', selectedRecord.get('country'));
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);

		}
	},

	populateClientBillingContactListBasedUponClient : function() {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientBillingContactListStore = me.getStore('clientBillingContactList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(clientBillingContactListStore, clientCmb);
		me.getStore('stateComboList').filter('iso', 'US');
		me.lookupReference('txtBillingClient').setValue(clientCmb.getRawValue());
	},

	onCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var countryCombo = me.lookupReference('countryCombo');
		me.lookupReference('stateCombo').clearValue();
		var stateStore = me.getStore('stateComboList');
		if (countryCombo.getValue()) {
			stateStore.filter('iso', countryCombo.getValue());
		}
	},
	
	onCheckCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var checkCountryCombo = me.lookupReference('countryCombo');
		me.lookupReference('checkStateCombo').clearValue();
		var checkStateStore = me.getStore('stateComboList');
		if (checkCountryCombo.getValue()) {
			checkStateStore.filter('iso', checkCountryCombo.getValue());
		}
	},

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientBillingContactForm');
		me.currentGrid = me.lookupReference('clientBillingContactGrid');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = clientCmb.getValue();
		formFieldValues.addressType = me.lookupReference('addressTypeCmb').getSelectedRecord().get('addressType');
		// Mixin - function to save the form
		if (me.currentForm.isValid() && !(me.isValidContent(formFieldValues.clientBillingContactId, me.lookupReference('addressTypeCmb').getValue(),formFieldValues.isWorksite,formFieldValues.isStaffing)) && Validation.isValidZipCode(this.lookupReference('countryCombo'), me.lookupReference('stateCombo'), me.lookupReference('txtZip'))) {
			if (formFieldValues.clientBillingContactId != null && formFieldValues.clientBillingContactId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		me.resetFormFields(me.lookupReference('clientBillingContactForm'));
		me.getStore('stateComboList').filter('iso', 'US');
		me.lookupReference('txtBillingClient').setValue(clientCmb.getRawValue());
	},

	isValidContent : function(clientBillingContactId, addressType, isWorksite, isStaffing) {
		var me = this;
		if (addressType == 'Main') {
			var gridListStore = me.lookupReference('clientBillingContactGrid').getStore();
			var recordCount = gridListStore.getCount();
			for (var i = 0; i < recordCount; i++ ) {
				var record = gridListStore.data.items[i];
				if (("Main" == record.get('addressType')) && (clientBillingContactId != record.get('clientBillingContactId'))) {
					Helper.showMessage('Error', 'Only one Main contact type can exist.', null, Ext.MessageBox.ERROR);
					return true;
				}
			}
		}
		if(isWorksite == 1 && isStaffing == 1){
		Helper.showMessage('Error', 'Only one Employer can be selected.', null, Ext.MessageBox.ERROR);
		return true;
		}
		return false;
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		me.reloadGrid(me.lookupReference('clientBillingContactGrid'), me.lookupReference('clientBillingContactForm'));
		me.getStore('stateComboList').filter('iso', 'US');
		me.lookupReference('txtBillingClient').setValue(clientCmb.getRawValue());
	}
});
