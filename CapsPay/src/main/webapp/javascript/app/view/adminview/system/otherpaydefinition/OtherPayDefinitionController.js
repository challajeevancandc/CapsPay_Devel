/**
* view controller of system's Other Pay Definition view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinitionController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-otherpaydefinition-viewctrl',
    otherPayScaleRateList : [],
    onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the current form object
			this.currentForm = this.lookupReference('otherPayDefinitionForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// setting the contract name and contract scale rate
			if(selectedRecord.get('otherPayScaleRateList').length > 0){
				this.otherPayScaleRateList = selectedRecord.get('otherPayScaleRateList');
				this.lookupReference('contractNameCombo').setValue(selectedRecord.get('otherPayScaleRateList')[0].contractId);
				this.lookupReference('contractScaleRateField').setValue(selectedRecord.get('otherPayScaleRateList')[0].scaleRate);
			}
			else{
				this.otherPayScaleRateList = [];
			}
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
 // Reseting the form
	onClearBtnClick : function(btn) {
		this.otherPayScaleRateList = [];
		this.resetFormFields(this.lookupReference('otherPayDefinitionForm'));
	},
    onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('otherPayDefinitionForm');
		this.currentGrid = this.lookupReference('otherPayDefinitionGrid');
		var formFieldValues = this.currentForm.getValues();
		this.otherPayScaleRateList = [{
			contractId : (this.lookupReference('contractNameCombo').getValue() != null) ? this.lookupReference('contractNameCombo').getValue() : null,
			otherPayDefinitionId : formFieldValues.otherPayDefinitionId != '' ? formFieldValues.otherPayDefinitionId : null,
			otherPayScaleRateId : (this.otherPayScaleRateList[0] != undefined) ? this.otherPayScaleRateList[0].otherPayScaleRateId : null,
			scaleRate : this.lookupReference('contractScaleRateField').getValue(),
			deleted : 0,
			updateCount : 0,
			updateDatetime : null,
			updateUser :  Helper.getLoginUserId()
		}];
		
		formFieldValues.otherPayScaleRateList = this.otherPayScaleRateList;
		if(this.currentForm.isValid()){
			// update the record
			if (formFieldValues.otherPayDefinitionId != null && formFieldValues.otherPayDefinitionId != '') {
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
