/**
* view controller of system's ExpenseDefinition view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-expensedefinition-viewctrl',
    expenseScaleRateList : [],
    expenseScaleRateId : undefined,
 // On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the current form object
			this.currentForm = this.lookupReference('expenseDefinitionForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// setting the contract name and contract scale rate
			if(selectedRecord.get('expenseScaleRateList').length > 0){
				this.expenseScaleRateList = selectedRecord.get('expenseScaleRateList');
				//this.lookupReference('contractNameCombo').setValue(selectedRecord.get('expenseScaleRateList')[0].contractId);
				//this.lookupReference('contractScaleRateField').setValue(selectedRecord.get('expenseScaleRateList')[0].scaleRate);
			}
			else{
				this.expenseScaleRateList = [];
			}
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	onIsTaxableChecked : function(checkbox, newValue, oldValue, eOpts) {
		if (newValue) {
			this.lookupReference('cbCanPayExpenseOnSeperateCheck').setDisabled(true);
			this.lookupReference('cbCanPayExpenseOnSeperateCheck').setValue(false);
		} else {
			this.lookupReference('cbCanPayExpenseOnSeperateCheck').setDisabled(false);
		}
		
	},
	// Reseting the form
	onClearBtnClick : function(btn) {
		this.expenseScaleRateList = [];
		this.expenseScaleRateId = undefined;
		this.resetFormFields(this.lookupReference('expenseDefinitionForm'));
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		this.expenseScaleRateList = [];
		this.expenseScaleRateId = undefined;
		this.reloadGrid(this.lookupReference('expenseDefinitionGrid'),	this.lookupReference('expenseDefinitionForm'));
		
	},
	
	onContractNameSelect : function(combo, record, eOpts){
			for(var i =0 ; i < this.expenseScaleRateList.length ; i++){
				if(record.get('contractId') == this.expenseScaleRateList[i].contractId ){
					if(this.expenseScaleRateList[i].scaleRate != undefined){
						this.lookupReference('contractScaleRateField').setValue(this.expenseScaleRateList[i].scaleRate);
						this.expenseScaleRateId = this.expenseScaleRateList[i].expenseScaleRateId;
						break;
					}
					else {
						this.lookupReference('contractScaleRateField').setValue(0);
						this.expenseScaleRateId = undefined;
						break;
					}
				} else {
					this.lookupReference('contractScaleRateField').setValue(0);
					this.expenseScaleRateId = undefined;
				}
			}
	},
	
	//findExpenseScale
	
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('expenseDefinitionForm');
		this.currentGrid = this.lookupReference('expenseDefinitionGrid');
		var formFieldValues = this.currentForm.getValues();
		if((this.lookupReference('contractNameCombo').getValue() != null)){
		this.expenseScaleRateList = [{
			contractId : (this.lookupReference('contractNameCombo').getValue() != null) ? this.lookupReference('contractNameCombo').getValue() : null,
			expenseDefinitionId : formFieldValues.expenseDefinitionId != '' ? formFieldValues.expenseDefinitionId : null,
			//expenseScaleRateId : (this.expenseScaleRateList[0] != undefined) ? this.expenseScaleRateList[0].expenseScaleRateId : null,
			expenseScaleRateId : (this.expenseScaleRateId != undefined ) ? this.expenseScaleRateId : null,
			scaleRate : this.lookupReference('contractScaleRateField').getValue(),
			deleted : 0,
			updateCount : 0,
			updateDatetime : null,
			updateUser :  Helper.getLoginUserId()
		}];
		
		formFieldValues.expenseScaleRateList = this.expenseScaleRateList;
		}
		if(this.currentForm.isValid()){
			// update the record
			if (formFieldValues.expenseDefinitionId != null && formFieldValues.expenseDefinitionId != '') {
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
