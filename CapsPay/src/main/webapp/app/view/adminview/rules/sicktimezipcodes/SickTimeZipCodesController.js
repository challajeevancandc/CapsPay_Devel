/**
 * Admin's rules - Sick Time zip code view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-sicktimezipcodes-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodeImportWindow'],
		
	// used this viewmodel initialization function to disable the save button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	
	onImportBtnClick : function(btn) {
		// import code will go here
		var me = this;
		var sickTimeAccrualRule = me.lookupReference('gridSickTimeAccrualRuleCmb');
		if (sickTimeAccrualRule != null) {
			var importWindow = Ext.create('CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodeImportWindow');
			var importWindowViewController = importWindow.getController();
			importWindowViewController.lookupReference('sickTimeZipCodeImportGrid').getStore().removeAll();
			importWindowViewController.lookupReference('sickTimeAccrualRuleIdRef').setValue(sickTimeAccrualRule.getValue());
			importWindowViewController.lookupReference('sickTimeAccrualRuleNameRef').setValue(sickTimeAccrualRule.getRawValue());
			importWindowViewController.parentViewController = me;
		} else {
			Helper.showMessage('Error', 'You must select Sick Time Accrual Rule before importing.', null, Ext.MessageBox.ERROR);
		}
	},
	
	onDownloadTemplateBtnClick : function(btn) {
		var me = this;
		window.open('sickTimeZipCodesController/downloadSample');
	},
	
	onSickTimeAccrualRuleSelect : function(cmb, rec, eOpts) {
		var me = this;
		var store = me.getStore('sickTimeZipCodesList');
		// load grid store(Sick Time Zip Codes) based upon sick time accrual rule id
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// find the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
		me.lookupReference('sickTimeZipCodesForm').reset();
	},
	
	// overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('sickTimeZipCodesForm');
		me.currentGrid = me.lookupReference('sickTimeZipCodesGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.sickTimeAccrualRuleId = me.lookupReference('gridSickTimeAccrualRuleCmb').getValue();
		if (me.currentForm.isValid()) {
			if (formFieldValues.sickTimeZipCodeId != null && formFieldValues.sickTimeZipCodeId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						// me.showPageSpecificMessageBasedUponUpdateCount(record);
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								me.reloadGrid(currentGrid, currentForm);
								Ext.MessageBox.hide();
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
					}
				} catch (ex) {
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
