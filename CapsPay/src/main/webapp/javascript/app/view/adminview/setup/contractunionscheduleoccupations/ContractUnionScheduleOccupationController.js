/**
 * Admin's setup - Contract Union Schedule Occupation detail viewcontroller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : [ 'CapsPay.view.adminview.setup.contractunionscheduleoccupations.OccupationCodeSearchWindow' ],
	alias : 'controller.setup-contractunionscheduleoccupation-viewctrl',
    defaultScheduleValues : {
		guaranteeDays : 0,
		distantGuaranteeDays : 0,
		guaranteeHours : 0,
		distantGuaranteeHours : 0,
		isCalcProdFee : 0
	},
	onContractSelect : function(cmb, rec, eOpts) {
		//reset the view fields
		this.resetViewFields();
		var contractNameCmb = this.lookupReference('gridContractNameCmb');
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load();
			this.populateWcType(cmb.getSelectedRecord().get('contractType'));
		}
	},
	
	resetViewFields : function (){
		var wcTypeStore = this.getStore('wcTypeComboList');
		wcTypeStore.removeAll();
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		unionLocalStore.removeAll();
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');
		contractUnionScheduleStore.removeAll();
		var contractUnionScheduleOccupationStore = this.getStore('setupContractUnionScheduleOccupationList');
		contractUnionScheduleOccupationStore.removeAll();
		this.lookupReference('contractUnionScheduleOccupationForm').reset();
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			//enabling save button
			saveBtn.setDisabled(true);
		}
		
	},
	
	onClearBtnClick : function(btn){
		this.lookupReference('contractUnionScheduleOccupationForm').reset();
		// load default schedule values
		this.lookupReference('guaranteeDaysField').setValue(this.defaultScheduleValues.guaranteeDays);
		this.lookupReference('distantGuaranteeDaysField').setValue(this.defaultScheduleValues.distantGuaranteeDays);
		this.lookupReference('guaranteeHoursField').setValue(this.defaultScheduleValues.guaranteeHours);
		this.lookupReference('distantGuaranteeHoursField').setValue(this.defaultScheduleValues.distantGuaranteeHours);
		this.lookupReference('calcProdFeeField').setValue(this.defaultScheduleValues.isCalcProdFee);
	},
	
	onRefreshrBtnClick : function(btn){
		this.lookupReference('contractUnionScheduleOccupationForm').reset();
		this.lookupReference('contractUnionScheduleOccupationGrid').getStore().reload();
		// load default schedule values
		this.lookupReference('guaranteeDaysField').setValue(this.defaultScheduleValues.guaranteeDays);
		this.lookupReference('distantGuaranteeDaysField').setValue(this.defaultScheduleValues.distantGuaranteeDays);
		this.lookupReference('guaranteeHoursField').setValue(this.defaultScheduleValues.guaranteeHours);
		this.lookupReference('distantGuaranteeHoursField').setValue(this.defaultScheduleValues.distantGuaranteeHours);
		this.lookupReference('calcProdFeeField').setValue(this.defaultScheduleValues.isCalcProdFee);
	},
	
	populateWcType : function(contractType) {
		//var contractType = this.lookupReference('dspContractType');
		var wcTypeStore = this.getStore('wcTypeComboList');
		if (contractType) {
			// To populate WORK zone List based on UnionLocalId and contractType
			wcTypeStore.getProxy().setExtraParams({
				'contractType' : contractType
			});
			wcTypeStore.load();
		}
	},
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var contractUnionCmb = this.lookupReference('gridContractUnoinLocalCmb');
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');
		contractUnionScheduleStore.removeAll();
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load();
		}
	},

	onContractUnionLocalScheduleSelect : function(cmb, record,	eOpts) {
		//set default value in form 
		this.setDefaultValue(record);
		// populate contract union schedule occupation list
		this.loadContractUnionScheduleOccupationList(cmb.getValue(),(this.lookupReference('isActiveCheckBox').getValue()? 1 : 0));
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	
	setDefaultValue :  function(record){
		if(record.get('guaranteeDays') != undefined && record.get('guaranteeDays').toString().length > 0){
			this.lookupReference('guaranteeDaysField').setValue(record.get('guaranteeDays'));
			this.lookupReference('distantGuaranteeDaysField').setValue(record.get('guaranteeDays'));
			this.defaultScheduleValues.guaranteeDays = (record.get('guaranteeDays') != null) ? record.get('guaranteeDays') : 0;
			this.defaultScheduleValues.distantGuaranteeDays = (record.get('guaranteeDays') != null) ? record.get('guaranteeDays') : 0;
		}
		if(record.get('guaranteeHours') != undefined && record.get('guaranteeHours').toString().length > 0){
			this.lookupReference('guaranteeHoursField').setValue(record.get('guaranteeHours'));
			this.lookupReference('distantGuaranteeHoursField').setValue(record.get('guaranteeHours'));
			this.defaultScheduleValues.guaranteeHours = (record.get('guaranteeHours') != null) ? record.get('guaranteeHours') : 0;
			this.defaultScheduleValues.distantGuaranteeHours = (record.get('guaranteeHours') != null) ? record.get('guaranteeHours') : 0;
		}
		if(record.get('isPayProdFee') != undefined && record.get('isPayProdFee').toString().length > 0){
			if(record.get('isPayProdFee') != 1){
				this.lookupReference('calcProdFeeField').setValue(true);
				this.lookupReference('calcProdFeeField').enable();
				this.defaultScheduleValues.isCalcProdFee = 1;
			} else {
				this.lookupReference('calcProdFeeField').setValue(false);
				this.lookupReference('calcProdFeeField').disable();
				this.defaultScheduleValues.isCalcProdFee = 0;
			}
		} else {
			this.lookupReference('calcProdFeeField').setValue(false);
			this.lookupReference('calcProdFeeField').disable();
			this.defaultScheduleValues.isCalcProdFee = 0;
		}
	},
	
	onCalcProdFeeChange : function(field,newValue,oldValue){
		if(field.getValue()){
			this.lookupReference('calcProdFeeField').enable();
		} else {
			this.lookupReference('calcProdFeeField').disable();
		}
	},
	
	loadContractUnionScheduleOccupationList : function(contractUnionScheduleId ,isActive){
		var contractUnionScheduleOccupationStore = this.getStore('setupContractUnionScheduleOccupationList');
		contractUnionScheduleOccupationStore.removeAll();
		contractUnionScheduleOccupationStore.getProxy().setExtraParams({
			'contractUnionScheduleId' : contractUnionScheduleId,
		    'isActive' : isActive
		});
		contractUnionScheduleOccupationStore.load();
	},
	
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('contractUnionScheduleOccupationForm');
		this.currentGrid = this.lookupReference('contractUnionScheduleOccupationGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractUnionScheduleId = this.lookupReference('contractUnionScheduleCombo').getValue();
		//Mixin - function to save the form
		if(this.currentForm.isValid()){
			if (formFieldValues.contractUnionId != null && formFieldValues.contractUnionId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	
	// used this viewmodel initialization function to disable
	// the save
	// button when
	// viewmodel is
	// initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query(
				'button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	openOccupationCodeSearchWin : function(btn) {
		// open cost code search window
		var me = this ;
		var occupationCodeSearchWindow = Ext.create('CapsPay.view.adminview.setup.contractunionscheduleoccupations.OccupationCodeSearchWindow');
		var occupationCodeSearchViewController = occupationCodeSearchWindow.getController();
		if(this.lookupReference('txtOccupationCode')){
			if(this.lookupReference('txtOccupationCode').getValue().trim() != '') {
				occupationCodeSearchViewController.lookupReference('txtOccupationCode').setValue(this.lookupReference('txtOccupationCode').getValue());
				var occupationCodeSearchStore = occupationCodeSearchViewController.getStore('occupationCodeSearchList');
				occupationCodeSearchStore.getProxy().setExtraParams({
					'occupationCode' : me.lookupReference('txtOccupationCode').getValue().trim()
				});
				occupationCodeSearchStore.load();
			}
		}
		// pass parent controller to pop up window
		occupationCodeSearchViewController.parentViewController = me;
	}
});
