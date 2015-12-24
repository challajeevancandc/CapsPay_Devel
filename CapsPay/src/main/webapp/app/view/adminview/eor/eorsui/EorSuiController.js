/**
 * Eor - Eor SUI detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eorsui.EorSuiController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-sui-viewctrl',

	// For year combo store
	onYearViewRender : function() {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = this.getStore('yearComboList');
		// load year combo 
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},

	onYearSelect : function(cmb, rec, eOpts) {
		//load eor sui list
		this.loadEorSuiListByYear();
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	
	onYearEnter : function(field, e){
        if (e.getKey() == e.ENTER) {
        	//load eor sui list
    		this.loadEorSuiListByYear();
        }
    },
    
    onKeyUp : function( field, e, eOpts){
    	if(field.getRawValue().trim() !=  '' && field.getRawValue().length == 4){
    		//load eor sui list
    		this.loadEorSuiListByYear();
    	}
    },
    
    loadEorSuiListByYear : function(){
    	var regExp = /^\.?\d+$/;
    	if(!regExp.test(this.lookupReference('eorSuiYearCombo').getRawValue().trim())){
    		Helper.showMessage('Information','Please enter valid year', null, Ext.MessageBox.INFO);
    		return ;
    	}
    	// load eor sui list based upon year
		var store = this.getStore('eorSuiList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var yearCmb = this.lookupReference('eorSuiYearCombo');
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'year' : yearCmb.getRawValue()
			});
			store.load();
		}
		var recordIndex = this.getStore('yearComboList').findExact('year',parseInt(this.lookupReference('eorSuiYearCombo').getRawValue()));
		if(recordIndex == -1){
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',this.getView())[0];
			saveBtn.setDisabled(false);
			// if year does not exist in combo then reload year combo
			this.getStore('yearComboList').reload();
		}
    },
   // Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		if(this.lookupReference('eorSuiYearCombo').getRawValue().trim() == "") {
			var gridStore = this.lookupReference('eorSuiGrid').getStore();
			gridStore.getProxy().setExtraParams({});
		}
		this.reloadGrid(this.lookupReference(this.getView().gridReference),	this.lookupReference(this.getView().formReference));
	},
	// overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('eorSuiForm');
		this.currentGrid = this.lookupReference('eorSuiGrid');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.year = this.lookupReference('eorSuiYearCombo').getRawValue();
		formFieldValues.eorId = eorCmb.getValue();
		// Mixin - function to save the form
		if(this.currentForm.isValid() && this.isYearValid()){
		if (formFieldValues.eorSuiId != null && formFieldValues.eorSuiId != '') { // update the record
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
		}
	},
	
	isYearValid : function() {
		var year = this.lookupReference('eorSuiYearCombo').getValue();
		if (year == null) {
			Helper.showMessage('Error','You must select Year',null,Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	},
	/*
	 * used this viewmodel initialization function to disable the save
	 * button when viewmodel is initializing
	 */
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	// Reseting the form
	onClearBtnClick : function(btn) {
		this.resetFormFields(this.lookupReference('eorSuiForm'));
		this.lookupReference('fileUpload').hide();
	},
	onExportBtnClick : function(btn) {
		// export code will go here
	},
	onImportBtnClick : function(btn) {
		// import code will go here
		this.lookupReference('fileUpload').show();
	},
	onUploadBtnClick : function(btn) {
		alert('btn click');
	}
});
