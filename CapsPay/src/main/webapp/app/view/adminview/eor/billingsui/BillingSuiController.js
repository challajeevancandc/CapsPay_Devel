/**
 * Eor - Billing SUI detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.billingsui.BillingSuiController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.adminview.eor.billingsui.BillingSuiImportWindow'],
	alias : 'controller.eor-billingsui-viewctrl',

	// For year combo store
	onYearViewRender : function() {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = this.getStore('yearComboList');
		// load billing sui list based upon year
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},
	
	onImportBtnClick : function(btn) {
		// import code will go here
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		if (eorId != null) {
			var importWindow = Ext.create('CapsPay.view.adminview.eor.billingsui.BillingSuiImportWindow');
			var importWindowViewController = importWindow.getController();
			importWindowViewController.lookupReference('billingSuiImportGrid').getStore().removeAll();
			importWindowViewController.lookupReference('eorIdRef').setValue(eorId);
		} else {
			Helper.showMessage('Error', 'You must select eor before importing.', null, Ext.MessageBox.ERROR);
		}
	},

	onYearSelect : function(cmb, rec, eOpts) {
		// load eor sui list
		this.loadBillingSuiListByYear();
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},

	onYearEnter : function(field, e) {
		if (e.getKey() == e.ENTER) {
			// load billing sui list
			this.loadBillingSuiListByYear();
		}
	},

	onKeyUp : function(field, e, eOpts) {
		if (field.getRawValue().trim() != '' && field.getRawValue().length == 4) {
			// load billing sui list
			this.loadBillingSuiListByYear();
		}
	},

	loadBillingSuiListByYear : function() {
		var regExp = /^\.?\d+$/;
		if (!regExp.test(this.lookupReference('billingSuiYearCombo').getRawValue().trim())) {
			Helper.showMessage('Information', 'Please enter valid year', null, Ext.MessageBox.INFO);
			return;
		}
		// load billing sui list based upon year
		var store = this.getStore('billingSuiList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var yearCmb = this.lookupReference('billingSuiYearCombo');
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'year' : yearCmb.getRawValue()
			});
			store.load();
		}
		var recordIndex = this.getStore('yearComboList').findExact('year', parseInt(this.lookupReference('billingSuiYearCombo').getRawValue()));
		if (recordIndex == -1) {
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
			saveBtn.setDisabled(false);
			// if year does not exist in combo then reload year combo
			this.getStore('yearComboList').reload();
		}
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		if (this.lookupReference('billingSuiYearCombo').getRawValue().trim() == "") {
			var gridStore = this.lookupReference('billingSuiGrid').getStore();
			gridStore.getProxy().setExtraParams({});
		}
		this.reloadGrid(this.lookupReference(this.getView().gridReference), this.lookupReference(this.getView().formReference));
	},

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('billingSuiForm');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.year = this.lookupReference('billingSuiYearCombo').getValue();
		formFieldValues.eorId = eorCmb.getValue();
		// Mixin - function to save the form
		if (this.currentForm.isValid() && this.isYearValid()) {
			if (formFieldValues.billingSuiId != null && formFieldValues.billingSuiId != '') { // update the record
				this.saveFormDetails(this.lookupReference('billingSuiGrid'), this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.lookupReference('billingSuiGrid'), this.currentForm, formFieldValues, false);
			}
		}
	},

	isYearValid : function() {
		var year = this.lookupReference('billingSuiYearCombo').getValue();
		if (year == null) {
			Helper.showMessage('Error', 'You must select Year', null, Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},
	/* used this viewmodel initialization function to disable the save button when viewmodel is initializing */
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	// Reseting the form
	onClearBtnClick : function(btn) {
		this.resetFormFields(this.lookupReference(this.getView().formReference));
		this.lookupReference('fileUpload').hide();
	},
	
	onExportBtnClick : function(btn) {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var yearCmb = me.lookupReference('billingSuiYearCombo');
		var billingSuiGridStore = me.lookupReference('billingSuiGrid').getStore();
		if (billingSuiGridStore.data.length > 0) {
			var paramsObject = {
					eorId : eorCmb.getValue(),
					year : yearCmb.getRawValue() == '' ? billingSuiGridStore.getAt(0).data.year : yearCmb.getRawValue()	
			};
			me.sendAjaxRequestforBillingSui('billingSuiController/getBillingSuiListExport', paramsObject);
		} else {
			Helper.showMessage('Error', 'There are no rows to export.', null, Ext.MessageBox.ERROR);
		}
	},
	
	sendAjaxRequestforBillingSui : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?eorId=" + paramsObject.eorId + "&year=" + paramsObject.year, "_blank");
		return;
	},
	
	onUploadBtnClick : function(btn) {
		alert('btn click');
	}
});
