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
		var me = this;
		me.clearComboStore();
		var contractNameCmb = me.lookupReference('gridContractNameCmb');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records,operation,success){
				if(success){
					if(unionLocalStore.getCount() == 1){
						//me.lookupReference('gridContractUnoinLocalCmb').select(unionLocalStore.getAt(0));
						var selectedRecord = unionLocalStore.getAt(0);
						var contractUnionCombo = me.lookupReference('gridContractUnoinLocalCmb');
						contractUnionCombo.select(selectedRecord);
						contractUnionCombo.fireEvent('select',contractUnionCombo,selectedRecord);
					}
				}
			});
			me.populateWcType(cmb.getSelectedRecord().get('contractType'));
		}
	},
	clearComboStore : function() {
		var me = this;
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		unionLocalStore.removeAll();
		me.lookupReference('gridContractUnoinLocalCmb').clearValue();
		//me.lookupReference('contractUnoinLocalCmb').setValue('');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
		contractUnionScheduleStore.removeAll();
		me.lookupReference('contractUnionScheduleCombo').clearValue();
		//me.lookupReference('contractUnoinScheduleCmb').setValue('');
		var workZoneStore = me.getStore('wcTypeComboList');
		workZoneStore.removeAll();
		me.lookupReference('workZoneCmb').clearValue();
		//me.lookupReference('workZoneCmb').setValue('');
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
		var me = this;
		var contractUnionCmb = me.lookupReference('gridContractUnoinLocalCmb');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load(function(records,operation,success){
				if(success){
					if(contractUnionScheduleStore.getCount() == 1){
						var selectedRecord = contractUnionScheduleStore.getAt(0);
						var contractUnionScheduleCombo = me.lookupReference('contractUnionScheduleCombo');
						contractUnionScheduleCombo.select(selectedRecord);
						contractUnionScheduleCombo.fireEvent('select',contractUnionScheduleCombo,selectedRecord);
					}
				}
			});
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
			//enabling save button
			saveBtn.setDisabled(false);
		}
	},
	
	setDefaultValue :  function(record){
		if(record.get('guaranteeDays') != undefined && record.get('guaranteeDays').toString().length > 0){
			this.lookupReference('guaranteeDaysField').setValue(record.get('guaranteeDays'));
			this.lookupReference('distantGuaranteeDaysField').setValue(record.get('distantGuaranteeDays'));
			this.defaultScheduleValues.guaranteeDays = (record.get('guaranteeDays') != null) ? record.get('guaranteeDays') : 0;
			this.defaultScheduleValues.distantGuaranteeDays = (record.get('distantGuaranteeDays') != null) ? record.get('distantGuaranteeDays') : 0;
		}
		if(record.get('guaranteeHours') != undefined && record.get('guaranteeHours').toString().length > 0){
			this.lookupReference('guaranteeHoursField').setValue(record.get('guaranteeHours'));
			this.lookupReference('distantGuaranteeHoursField').setValue(record.get('distantGuaranteeHours'));
			this.defaultScheduleValues.guaranteeHours = (record.get('guaranteeHours') != null) ? record.get('guaranteeHours') : 0;
			this.defaultScheduleValues.distantGuaranteeHours = (record.get('distantGuaranteeHours') != null) ? record.get('distantGuaranteeHours') : 0;
		}
		if(record.get('isPayProdFee') != undefined && record.get('isPayProdFee').toString().length > 0){
			if(record.get('isPayProdFee') == 1){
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
		if(me.lookupReference('txtOccupationCode').getValue()){
			if(me.lookupReference('txtOccupationCode').getValue().trim() != '') {
				occupationCodeSearchViewController.lookupReference('txtOccupationCode').setValue(me.lookupReference('txtOccupationCode').getValue());
				var occupation = occupationCodeSearchViewController.lookupReference('occupationCodeSearchableFieldCmb').getValue();
				var occupationCodeSearchStore = occupationCodeSearchViewController.getStore('occupationCodeSearchList');
				occupationCodeSearchStore.getProxy().setExtraParams({
					'occupationType' : occupation,
					'occupationCode' : me.lookupReference('txtOccupationCode').getValue().trim()
				});
				occupationCodeSearchStore.load(function(records,operation,success){
					if(success){
						if(occupationCodeSearchStore.getCount() == 0){
							Helper.showMessage('Error','No Occupation found for this criteria.',null,Ext.MessageBox.ERROR);
						}
					}
				});
			}
		}
		// pass parent controller to pop up window
		occupationCodeSearchViewController.parentViewController = me;
	}
});
