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
			//Getting the current form object
			debugger;
			this.currentForm = this.lookupReference('feeTypeForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// setting the contract name and contract scale rate
			var feeWorkersCompensationDtoList = [];
			feeWorkersCompensationDtoList = selectedRecord.get('feeWorkersCompensationDtoList');
			// Check for deactivated sets.
            
            if (feeWorkersCompensationDtoList) {
            	var json = [];
    			// json = '[';
    			var deactivatedSets = "";
	            for(var i =0 ; i < feeWorkersCompensationDtoList.length ; i++) {
	                if (feeWorkersCompensationDtoList[i].workersCompensationType) {
	                    if (deactivatedSets.length > 0) deactivatedSets += '","';
	                    deactivatedSets += feeWorkersCompensationDtoList[i].workersCompensationType;
	                    json[i] = feeWorkersCompensationDtoList[i].workersCompensationType; 
	                }
	            }
	            //json += '"' + deactivatedSets + '"' + ']';
				
				var itemSelectorField = this.lookupReference('workersCompensationType');
				itemSelectorField.setValue(json);
			}
//			itemSelectorField.setValue(["ACTOR", "BUS DRIVER"]);
			
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		debugger;
		this.currentForm = this.lookupReference('feeTypeForm');
		this.currentGrid = this.lookupReference('feeTypeGrid');
		var formFieldValues = this.currentForm.getValues();
		
		var feeWorkersCompensation = this.lookupReference('feeTypeWCompForm').getValues();
		
		var itemSelectorField = this.lookupReference('itemSelectorField').getValue();
		Ext.apply(itemSelectorField,feeWorkersCompensation);
		
		var feeWorkersCompensationDtoList = [];
		feeWorkersCompensationDtoList.push(itemSelectorField);
		/*this.expenseScaleRateList = [{
			contractId : (this.lookupReference('contractNameCombo').getValue() != null) ? this.lookupReference('contractNameCombo').getValue() : null,
			expenseDefinitionId : formFieldValues.expenseDefinitionId != '' ? formFieldValues.expenseDefinitionId : null,
			//expenseScaleRateId : (this.expenseScaleRateList[0] != undefined) ? this.expenseScaleRateList[0].expenseScaleRateId : null,
			expenseScaleRateId : (this.expenseScaleRateId != undefined ) ? this.expenseScaleRateId : null,
			scaleRate : this.lookupReference('contractScaleRateField').getValue(),
			deleted : 0,
			updateCount : 0,
			updateDatetime : null,
			updateUser :  Helper.getLoginUserId()
		}];*/
		
		formFieldValues.feeWorkersCompensationDtoList = feeWorkersCompensationDtoList;
		
		if(this.currentForm.isValid()) {
//		if(this.currentForm.isValid() && this.isFeeTypeValid(this.lookupReference('cbBasedOnWcomp'),this.lookupReference('cmbWCompType1'))){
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
