/**
 * Admin's setup - FeeType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.feetype.FeeTypeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-feetype-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	// For Overhead type combo store
	onOverheadTypeViewRender : function() {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = this.getStore('overheadTypeList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store feeTypeId
			this.feeTypeId = selectedRecord.get('feeTypeId');
			//Getting the current form object
			this.currentForm = this.lookupReference('feeTypeForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var feeWorkersCompensationListStore = this.getStore('feeWorkersCompensationList');
			feeWorkersCompensationListStore.getProxy().setExtraParams({
				feeTypeId : selectedRecord.get('feeTypeId')
			});
//			feeWorkersCompensationListStore.load();
			
			feeWorkersCompensationListStore.load(function(records,operation,success){
				if(success){
					Ext.MessageBox.hide();
					if(records.length > 0){						
						if (feeWorkersCompensationListStore) {
			            	var json = [];
			    			var selectedWComp = "";
				            for(var i =0 ; i < feeWorkersCompensationListStore.getCount() ; i++) {
				                if (feeWorkersCompensationListStore.getAt(i).data.workersCompensationType) {
				                    if (selectedWComp.length > 0) selectedWComp += '","';
				                    selectedWComp += feeWorkersCompensationListStore.getAt(i).data.workersCompensationType;
				                    json[i] = feeWorkersCompensationListStore.getAt(i).data.workersCompensationType; 
				                }
				            }							
							var itemSelectorField = me.lookupReference('workersCompensationType');
							itemSelectorField.setValue(json);
						}
					}
				}
			});
			
		}
	},
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('feeTypeForm');
		this.currentGrid = this.lookupReference('feeTypeGrid');
		var feeTypesForm = this.lookupReference('feeTypesForm').getValues();
//		var formFieldValues = this.currentForm.getValues();
		var feeWorkersCompensation = [];
		feeWorkersCompensation = this.lookupReference('feeTypeWCompForm').getValues();
		feeWorkersCompensation.feeTypeId = this.lookupReference('feeTypeId').getValue();
		var feeWorkersCompensationDtoList = [];
		var itemSelectorFieldList = [];
		itemSelectorFieldList = this.lookupReference('workersCompensationType').getValue();
//		Ext.apply(itemSelectorField,feeWorkersCompensation);
		
//		var json = [];
		// json = '[';
		var workersCompensationType = "";
        for(var i =0 ; i < itemSelectorFieldList.length ; i++) {
            if (itemSelectorFieldList[i]) {
                if (workersCompensationType.length > 0) workersCompensationType = '';
                	 workersCompensationType = itemSelectorFieldList[i];                	 
            }
            feeWorkersCompensation.workersCompensationType = workersCompensationType
          feeWorkersCompensationDtoList.push(feeWorkersCompensation);
        }
		
        feeTypesForm.feeWorkersCompensationDtoList = feeWorkersCompensationDtoList;
        var formFieldValues = feeTypesForm;
		
//		formFieldValues.feeWorkersCompensationDtoList = feeWorkersCompensationDtoList;
		
//		if(this.currentForm.isValid()) {
		if(this.currentForm.isValid() && this.isFeeTypeValid(this.lookupReference('cbBasedOnWcomp'),this.lookupReference('cmbWCompType1'))){
			// update the record
			if (formFieldValues.feeTypeId != null && formFieldValues.feeTypeId != '') { 
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	
	isFeeTypeValid : function(cbBasedOnWcomp, cmbWCompType1) {
		if(cbBasedOnWcomp.getValue() && cmbWCompType1.getValue() == null) {
			Helper.showMessage('Error','You must select at least one WComp code',null,Ext.MessageBox.ERROR);
			cmbWCompType1.focus();
			return false;
		}
		return true;
	}
});
