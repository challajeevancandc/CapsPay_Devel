/**
 * Admin's setup - w/c group details view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailsController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-wcgroupdetails-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	onWcCodeSelect : function(cmb, rec, eOpts) {
		if (cmb.getSelectedRecord()) {
			this.lookupReference('wcCodeDescription').setValue(cmb.getSelectedRecord().get('description'));
		}
	},
	
	onImportBtnClick : function(btn) {
		// import code will go here
		var me = this;
		var wcGroupCmb = me.lookupReference('wcGroupCmb');
		if (wcGroupCmb.getValue() != null) {
			var importWindow = Ext.create('CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailImportWindow');
			var importWindowViewController = importWindow.getController();
			importWindowViewController.lookupReference('wcGroupDetailImportGrid').getStore().removeAll();
			importWindowViewController.lookupReference('wcGroupDetailIdRef').setValue(wcGroupCmb.getValue());
		} else {
			Helper.showMessage('Error', 'You must select W/C group before importing.', null, Ext.MessageBox.ERROR);
		}
	},

	onWcGroupStateSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.lookupReference('wcGroupDetailsForm').reset();
		var wcGroupCmb = me.lookupReference('wcGroupCmb');
		var stateCmb = me.lookupReference('wcGroupStateCmb');
		var store = me.getStore('setupWcGroupDetailsList');
		// load w/c group details based upon state
		// Helper.getStoreRecordsBasedUponId(store, cmb);

		if (wcGroupCmb.getValue() && stateCmb.getValue()) {
			store.getProxy().setExtraParams({
				'wcGroupId' : wcGroupCmb.getValue(),
				'state' : stateCmb.getValue()
			});
			store.load();

			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
		}
	},

	// saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('wcGroupDetailsForm');
		me.currentGrid = me.lookupReference('wcGroupDetailsGrid');
		var wcGroupCmb = me.lookupReference('wcGroupCmb');
		var stateCmb = me.lookupReference('wcGroupStateCmb');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.wcGroupId = wcGroupCmb.getValue();
		formFieldValues.state = stateCmb.getValue();
		// update the record
		if (formFieldValues.wcGroupDetailId != null && formFieldValues.wcGroupDetailId != '') {
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
	},
	
	onExportBtnClick : function(btn) {
		var me = this;
		var wcGroupCmb = me.lookupReference('wcGroupCmb');
		if (wcGroupCmb.getValue()) {
			var paramsObject = {
					wcGroupId : wcGroupCmb.getValue()	
			};
			me.sendAjaxRequestforWcGroupExport('wcGroupDetailsController/getWcGroupDetailExportList', paramsObject);
		} else {
			Helper.showMessage('Error', 'There are no rows to export.', null, Ext.MessageBox.ERROR);
		}
	},
	
	sendAjaxRequestforWcGroupExport : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?wcGroupId=" + paramsObject.wcGroupId, "_blank");
		return;
	},

	// used this viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
