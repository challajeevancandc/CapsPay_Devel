/**
 * view controller of system's Zip Codes Location Mapping view
 * 
 * @author Sh@un
 */

Ext.define('CapsPay.view.adminview.system.zipcodeslocationmapping.ZipCodesLocationMappingController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.system-zipcodeslocationmapping-viewctrl',

	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.currentForm = me.lookupReference('zipCodesLocationMappingForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},

	onStateComboSelect : function(cmb, rec, eOpts) {
		var me = this;
		var stateCombo = me.lookupReference('stateCombo');
		var locationCodeStore = me.getStore('locationCodeList');
		locationCodeStore.removeAll();
		me.lookupReference('locationStateCodeCombo').clearValue();
		if (stateCombo.getValue()) {
			// To populate the  based on contractID
			locationCodeStore.load({
				params:{
					filterParam : stateCombo.selection.data.iso
				},
				callback: function(records, operation, success) {
					if (success) {
						locationCodeStore.filter('state', stateCombo.getValue());
					}
				}
			});
		}
	},

	onLocationCodeSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.resetFormFields(me.lookupReference('zipCodesLocationMappingForm'));
		me.loadZipCodesList(true);
		me.lookupReference('locationStateDisplay').setValue(me.lookupReference('locationStateCodeCombo').getRawValue());
	},
	loadZipCodesList : function(isGridListReload) {
		var me = this;
		//me.clearComboStore(true, true, true, true);
		var locationComboList = me.lookupReference('locationStateCodeCombo');
		var store = me.getStore('zipCodesGridLocationMappingList');
		if (locationComboList.getValue()) {
			if (isGridListReload) {
				store.removeAll();
				store.getProxy().setExtraParams({
					'locationId' : locationComboList.getValue()
				});
				store.load();
			}
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
			var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
			if (refreshBtn) {
				// enabling refresh button
				refreshBtn.setDisabled(false);
			}
		}
	},
	// // saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('zipCodesLocationMappingForm');
		me.currentGrid = me.lookupReference('zipCodesLocationMappingGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.locationId = me.lookupReference('locationStateCodeCombo').getValue();
		formFieldValues.country = me.lookupReference('stateCombo').displayTplData[0].iso;
		formFieldValues.updateUser = Helper.getLoginUserId();
		formFieldValues.deleted = 0;
		me.showProgressWindow('Updating, please wait...', 'Updating...');
		if (me.currentForm.isValid()) {
			me.crudForZipCodes(formFieldValues);
		}
	},

	crudForZipCodes : function(formFieldValues) {
		var me = this;
		Ext.Ajax.request({
			url: 'zipCodesLocationMappingController/saveOrUpdateZipCodesLocation',
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formFieldValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					Ext.MessageBox.hide();
					me.onRefreshBtnClick();
				} catch(ex) {
					//console.log("Errro in Zip Codes Screen : " + ex.Message);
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
	// Clearing the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('zipCodesLocationMappingForm'));
		me.lookupReference('locationStateDisplay').setValue(me.lookupReference('locationStateCodeCombo').getRawValue());
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('zipCodesLocationMappingGrid'), me.lookupReference('zipCodesLocationMappingForm'));
		me.lookupReference('locationStateDisplay').setValue(me.lookupReference('locationStateCodeCombo').getRawValue());
	},

	// Deleting the record
	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('zipCodesLocationMappingForm');
		me.currentGrid = me.lookupReference('zipCodesLocationMappingGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.locationId = me.lookupReference('locationStateCodeCombo').getValue();
		formFieldValues.updateUser = Helper.getLoginUserId();
		formFieldValues.deleted = 1;
		me.showProgressWindow('Deleting, please wait...', 'Deleting...');
		me.crudForZipCodes(formFieldValues);
	}
});
