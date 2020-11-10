/**
 * Eor - Eor SUI detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eorsui.EorSuiController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.adminview.eor.eorsui.EorSuiImportWindow'],
	alias : 'controller.eor-sui-viewctrl',
	
	
	onImportBtnClick : function(btn) {
		// import code will go here
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
//		var year = me.lookupReference('eorSuiYearCombo').getRawValue();
		if (eorId != null) {
			var importWindow = Ext.create('CapsPay.view.adminview.eor.eorsui.EorSuiImportWindow');
			var importWindowViewController = importWindow.getController();
			importWindowViewController.lookupReference('eorSuiImportGrid').getStore().removeAll();
			importWindowViewController.lookupReference('eorIdRef').setValue(eorId);
		} else {
			Helper.showMessage('Error', 'You must select eor before importing.', null, Ext.MessageBox.ERROR);
		}
	},

	// For year combo store
	onYearViewRender : function() {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = me.getStore('yearComboList');
		store.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
		});
		store.load();
	},

	onYearSelect : function(cmb, rec, eOpts) {
		var me = this;
		// load eor sui list
		me.loadEorSuiListByYear();
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},

	onYearEnter : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			// load eor sui list
			me.loadEorSuiListByYear();
		}
	},

	onKeyUp : function(field, e, eOpts) {
		var me = this;
		if (field.getRawValue().trim() != '' && field.getRawValue().length == 4) {
			// load eor sui list
			me.loadEorSuiListByYear();
		}
	},

	loadEorSuiListByYear : function() {
		var me = this;
		var regExp = /^\.?\d+$/;
		if (!regExp.test(me.lookupReference('eorSuiYearCombo').getRawValue().trim())) {
			Helper.showMessage('Information', 'Please enter valid year', null, Ext.MessageBox.INFO);
			return;
		}
		// load eor sui list based upon year
		var store = me.getStore('eorSuiList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var yearCmb = me.lookupReference('eorSuiYearCombo');
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'year' : yearCmb.getRawValue()
			});
			store.load();
		}
		var recordIndex = me.getStore('yearComboList').findExact('year', parseInt(me.lookupReference('eorSuiYearCombo').getRawValue()));
		if (recordIndex == -1) {
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
			saveBtn.setDisabled(false);
			// if year does not exist in combo then reload year combo
			me.getStore('yearComboList').reload();
		}
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		if (me.lookupReference('eorSuiYearCombo').getRawValue().trim() == "") {
			var gridStore = me.lookupReference('eorSuiGrid').getStore();
			gridStore.getProxy().setExtraParams({});
		}
		me.reloadGrid(me.lookupReference(me.getView().gridReference), me.lookupReference(me.getView().formReference));
	},
	// overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorSuiForm');
		me.currentGrid = me.lookupReference('eorSuiGrid');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.year = me.lookupReference('eorSuiYearCombo').getRawValue();
		formFieldValues.eorId = eorCmb.getValue();
		// Mixin - function to save the form
		if (me.currentForm.isValid() && me.isYearValid()) {
			if (formFieldValues.eorSuiId != null && formFieldValues.eorSuiId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	isYearValid : function() {
		var me = this;
		var year = me.lookupReference('eorSuiYearCombo').getValue();
		if (year == null) {
			Helper.showMessage('Error', 'You must select Year', null, Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},
	/*
	 * used this viewmodel initialization function to disable the save button when viewmodel is initializing
	 */
	initViewModel : function(viewModel) {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('eorSuiForm'));
		me.lookupReference('fileUpload').hide();
	},
	onExportBtnClick : function(btn) {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var yearCmb = me.lookupReference('eorSuiYearCombo');
		var eorGridStore = me.lookupReference('eorSuiGrid').getStore();
		if (eorGridStore.data.length > 0) {
			var paramsObject = {
					eorId : eorCmb.getValue(),
					year : yearCmb.getRawValue() == '' ? eorGridStore.getAt(0).data.year : yearCmb.getRawValue()	
			};
			me.sendAjaxRequestforEorSui('eorSUIController/getEorSUIListExport', paramsObject);
		} else {
			Helper.showMessage('Error', 'There are no rows to export.', null, Ext.MessageBox.ERROR);
		}
	},
	
	sendAjaxRequestforEorSui : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?eorId=" + paramsObject.eorId + "&year=" + paramsObject.year, "_blank");
		return;
	},
	
	onUploadBtnClick : function(btn) {
		alert('btn click');
	}
});
