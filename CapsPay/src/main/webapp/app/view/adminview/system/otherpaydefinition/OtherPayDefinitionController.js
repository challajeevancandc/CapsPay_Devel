/**
 * view controller of system's Other Pay Definition view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinitionController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.system-otherpaydefinition-viewctrl',
	otherPayScaleRateList : [],
	otherPayScaleRateId : undefined,
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the current form object
			this.currentForm = this.lookupReference('otherPayDefinitionForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// setting the contract name and contract scale rate
			if (selectedRecord.get('otherPayScaleRateList') != null && selectedRecord.get('otherPayScaleRateList').length > 0) {
				this.otherPayScaleRateList = selectedRecord.get('otherPayScaleRateList');
				// this.lookupReference('contractNameCombo').setValue(selectedRecord.get('otherPayScaleRateList')[0].contractId);
				// this.lookupReference('contractScaleRateField').setValue(selectedRecord.get('otherPayScaleRateList')[0].scaleRate);
			} else {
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
		this.otherPayScaleRateId = undefined;
		this.resetFormFields(this.lookupReference('otherPayDefinitionForm'));
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		this.otherPayScaleRateList = [];
		this.otherPayScaleRateId = undefined;
		this.reloadGrid(this.lookupReference('otherPayDefinitionGrid'), this.lookupReference('otherPayDefinitionForm'));

	},

	onContractNameSelect : function(combo, record, eOpts) {
		for (var i = 0; i < this.otherPayScaleRateList.length; i++ ) {
			if (record.get('contractId') == this.otherPayScaleRateList[i].contractId) {
				if (this.otherPayScaleRateList[i].scaleRate != undefined) {
					this.lookupReference('contractScaleRateField').setValue(this.otherPayScaleRateList[i].scaleRate);
					this.lookupReference('contractAffectsOtRateField').setValue(this.otherPayScaleRateList[i].isAffectsOtRate);
					this.otherPayScaleRateId = this.otherPayScaleRateList[i].otherPayScaleRateId;
					break;
				} else {
					this.lookupReference('contractScaleRateField').setValue(0);
					this.lookupReference('contractAffectsOtRateField').setValue(0);
					this.otherPayScaleRateId = undefined;
					break;
				}
			} else {
				this.lookupReference('contractScaleRateField').setValue(0);
				this.lookupReference('contractAffectsOtRateField').setValue(0);
				this.otherPayScaleRateId = undefined;
			}
		}
	},

	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('otherPayDefinitionForm');
		this.currentGrid = this.lookupReference('otherPayDefinitionGrid');
		var formFieldValues = this.currentForm.getValues();
		if ((this.lookupReference('contractNameCombo').getValue() != null)) {
			this.otherPayScaleRateList = [{
				contractId : (this.lookupReference('contractNameCombo').getValue() != null) ? this.lookupReference('contractNameCombo').getValue() : null,
				otherPayDefinitionId : formFieldValues.otherPayDefinitionId != '' ? formFieldValues.otherPayDefinitionId : null,
				// otherPayScaleRateId : (this.otherPayScaleRateList[0] != undefined) ? this.otherPayScaleRateList[0].otherPayScaleRateId : null,
				otherPayScaleRateId : (this.otherPayScaleRateId != undefined) ? this.otherPayScaleRateId : null,
				scaleRate : this.lookupReference('contractScaleRateField').getValue(),
				isAffectsOtRate : this.lookupReference('contractAffectsOtRateField').getValue() == true ? 1 : 0,
				deleted : 0,
				updateCount : 0,
				updateDatetime : null,
				updateUser : Helper.getLoginUserId()
			}];

			formFieldValues.otherPayScaleRateList = this.otherPayScaleRateList;
		}
		if (this.currentForm.isValid()) {
			// update the record
			if (formFieldValues.otherPayDefinitionId != null && formFieldValues.otherPayDefinitionId != '') {
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	}
});
