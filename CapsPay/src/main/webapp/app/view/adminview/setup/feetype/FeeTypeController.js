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
		var overheadTypeStore = this.getStore('overheadTypeList');
		var costCodeOverheadTypeStore = this.getStore('costCodeOverheadTypeList');
		var uploadFilesOverheadTypeStore = this.getStore('uploadFilesOverheadTypeList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(overheadTypeStore, eorCmb);
		Helper.getStoreRecordsBasedUponId(costCodeOverheadTypeStore, eorCmb);
		Helper.getStoreRecordsBasedUponId(uploadFilesOverheadTypeStore, eorCmb);
	},
	isBasedOnWorkersCompensationTypeChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('isExcludeWorkersCompensationTypeCb').show();
			me.lookupReference('feeTypeWCompForm').show();
		} else {
			me.lookupReference('feeTypeWCompForm').hide();
			me.lookupReference('workersCompensationType').clearValue();
			me.lookupReference('isExcludeWorkersCompensationTypeCb').hide();
			me.lookupReference('isExcludeWorkersCompensationTypeCb').setValue(false);
		}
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
		var me = this;
		me.currentForm = me.lookupReference('feeTypeForm');
		me.currentGrid = me.lookupReference('feeTypeGrid');
		var feeTypesForm = me.lookupReference('feeTypesForm').getValues();
		if (me.lookupReference('glAccountCmb').getSelectedRecord()) {
			feeTypesForm.glAccount = me.lookupReference('glAccountCmb').getSelectedRecord().get('glAccount');
		}
		if (me.lookupReference('overheadTypeCmb').getSelectedRecord()) {
			feeTypesForm.overheadType = me.lookupReference('overheadTypeCmb').getSelectedRecord().get('overheadType');
		}
		if (me.lookupReference('costCodeOverheadTypeCmb').getSelectedRecord()) {
			feeTypesForm.costCodeOverheadType = me.lookupReference('costCodeOverheadTypeCmb').getSelectedRecord().get('overheadType');
		}
		if (me.lookupReference('uploadFilesOverheadTypeCmb').getSelectedRecord()) {
			feeTypesForm.uploadFilesOverheadType = me.lookupReference('uploadFilesOverheadTypeCmb').getSelectedRecord().get('overheadType');
		}
		var feeWorkersCompensationDtoList = [];
		var itemSelectorFieldList = me.lookupReference('workersCompensationType').getValue();
        for(var i =0 ; i < itemSelectorFieldList.length ; i++) {
        	feeTypeWCompForm = me.lookupReference('feeTypeWCompForm').getValues();
    		feeTypeWCompForm.feeTypeId = me.lookupReference('feeTypeId').getValue();
            feeTypeWCompForm.workersCompensationType = itemSelectorFieldList[i];
            feeWorkersCompensationDtoList.push(feeTypeWCompForm);
        }
		feeTypesForm.feeWorkersCompensationDtoList = feeWorkersCompensationDtoList;
		
		var formFieldValues = feeTypesForm;		
//		if(this.currentForm.isValid()) {
		if(me.currentForm.isValid() && this.isFeeTypeValid()){
			// update the record
			if (formFieldValues.feeTypeId != null && formFieldValues.feeTypeId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	
	isFeeTypeValid : function() {
		if(this.lookupReference('cbBasedOnWcomp').getValue() && this.lookupReference('workersCompensationType').getValue().length <= 0) {
			Helper.showMessage('Error','You must select at least one WComp Type',null,Ext.MessageBox.ERROR);
//			cmbWCompType1.focus();
			return false;
		}
		return true;
	}
});
