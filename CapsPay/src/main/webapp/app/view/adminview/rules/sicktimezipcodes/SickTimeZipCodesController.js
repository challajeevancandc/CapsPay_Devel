/**
 * Admin's rules - Sick Time Accrual Rules view controller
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

		
	onSickRuleSelect : function(cmb, rec, eOpts) {
		console.log("DD");
		var me = this;
		var sickRuleNameCmb = me.lookupReference('gridSickRuleNameCmb');
		var sickTimeZipCodesStore = me.getStore('sicktimezipcodesList');
		if (sickRuleNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			sickTimeZipCodesStore.getProxy().setExtraParams({
				'sickRuleId' : sickRuleNameCmb.getValue()
			});
			sickTimeZipCodesStore.load();
		}
	},
	
	// overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		var sickRuleNameCmb = me.lookupReference('gridSickRuleNameCmb');
		me.currentForm = me.lookupReference('sicktimezipcodesForm');
		me.currentGrid = me.lookupReference('sicktimezipcodesGrid');
	
		var formFieldValues = me.currentForm.getValues();
		if(sickRuleNameCmb.getValue()) {
			formFieldValues.sickRuleId=sickRuleNameCmb.getValue();
		} 
		
		if (formFieldValues.sickTimeAccrualRuleId != null && formFieldValues.sickTimeAccrualRuleId != '') { // update the record
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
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
	},
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		selectedRecord.data.updateUser=selectedRecord.data.userId;
		if (selectedRecord != undefined) {
			// Getting the current form object
			this.currentForm = this.lookupReference(this.getView().formReference);
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
});
