/**
 * Client - Client Billing SUI detail ViewController.
 * 
 * @author kshahu 
 */

Ext.define('CapsPay.view.adminview.client.clientbillingsui.ClientBillingSuiController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.client-clientbillingsui-viewctrl',
	
	// For year combo store
	populateClientBillingSuiYearCombo : function() {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = this.getStore('clientBillingSuiYearComboList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},

	onYearSelect : function(yearCmb, rec, eOpts) {
		// reload eor sui list based upon year
		/*
		var store = this.getStore('clientBillingSuiList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		if (eorCmb) {
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'year' : yearCmb.getValue(),
				'clientId' : clientCmb.getValue()
			});
			store.load();
		}
		*/
		this.loadClientBillingSuiListByYear();
		// reload eor sui list based upon year
		// Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	
	onYearEnter : function(field, e){
        if (e.getKey() == e.ENTER) {
        	//load billing sui list
    		this.loadClientBillingSuiListByYear();
        }
    },
    
    onKeyUp : function( field, e, eOpts){
    	if(field.getRawValue().trim() !=  '' && field.getRawValue().length == 4){
    		//load billing sui list
    		this.loadClientBillingSuiListByYear();
    	}
    },
	
	 loadClientBillingSuiListByYear : function(){
		 	var me = this;
			me.resetFormFields(me.lookupReference('clientBillingSuiForm'));
	    	var regExp = /^\.?\d+$/;
	    	if(!regExp.test(me.lookupReference('clientBillingSuiYearCmb').getRawValue().trim())){
	    		Helper.showMessage('Information','Please enter valid year', null, Ext.MessageBox.INFO);
	    		return ;
	    	}
	    	// load billing sui list based upon year
		/*	var store = this.getStore('billingSuiList');
			var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			var yearCmb = this.lookupReference('clientBillingSuiYearCmb');
			if (eorCmb) {
				store.getProxy().setExtraParams({
					'eorId' : eorCmb.getValue(),
					'year' : yearCmb.getRawValue()
				});
				store.load();
			}*/
			
			var store = me.getStore('clientBillingSuiList');
			var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			var yearCmb = me.lookupReference('clientBillingSuiYearCmb');
			var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
			if (eorCmb) {
				store.getProxy().setExtraParams({
					'eorId' : eorCmb.getValue(),
					'year' : yearCmb.getValue(),
					'clientId' : clientCmb.getValue()
				});
				store.load();
			}
			
			var recordIndex = me.getStore('clientBillingSuiYearComboList').findExact('year',parseInt(me.lookupReference('clientBillingSuiYearCmb').getRawValue()));
			if(recordIndex == -1){
				// Searching the save button
				var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',me.getView())[0];
				saveBtn.setDisabled(false);
				// if year does not exist in combo then reload year combo
				me.getStore('clientBillingSuiYearComboList').reload();
			}
	    },
		// Refreshing the grid data
		onRefreshBtnClick : function(btn) {
			if(this.lookupReference('clientBillingSuiYearCmb').getRawValue().trim() == "") {
				var gridStore = this.lookupReference('clientBillingSuiGrid').getStore();
				gridStore.getProxy().setExtraParams({});
			}
			this.reloadGrid(this.lookupReference(this.getView().gridReference),	this.lookupReference(this.getView().formReference));
		},
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('clientBillingSuiForm');
		this.currentGrid = this.lookupReference('clientBillingSuiGrid');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.year = this.lookupReference('clientBillingSuiYearCmb').getValue();
		formFieldValues.eorId = eorCmb.getValue();
		formFieldValues.clientId = clientCmb.getValue();
		if(this.currentForm.isValid() && this.isYearValid()){
			//Mixin - function to save the form
			if (formFieldValues.clientBillingSuiId != null && formFieldValues.clientBillingSuiId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	
	isYearValid : function() {
		var year = this.lookupReference('clientBillingSuiYearCmb').getValue();
		if (year == null) {
			Helper.showMessage('Error','You must select Year',null,Ext.MessageBox.ERROR);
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
		this.resetFormFields(this.lookupReference('clientBillingSuiForm'));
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
