/**
 * view controller of setup's contract-union-schedule detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionschedules.ContractUnionScheduleController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-contractunionschedule-viewctrl',
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('contractUnionScheduleForm');
		this.currentGrid = this.lookupReference('contractUnionScheduleGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractUnionId = this.lookupReference('unionLocalCombo').getValue();
		if(this.currentForm.isValid() && this.isContractUnionScheduleValid(this.lookupReference('nfGuaranteeHrs'),
				this.lookupReference('cbHideGuaranteeHrs'),this.lookupReference('cbOnCallInd'),
				this.lookupReference('cbPaySameAsNonExempt'),this.lookupReference('cbPayGoldOTOnly'),
				this.lookupReference('cbPayMP'),this.lookupReference('cbPayNP'),
				this.lookupReference('cbPayRV'),this.lookupReference('cbPayLD'),
				this.lookupReference('cbVenueMaintCostcodeTime'),this.lookupReference('venueMaintCostcodeValue'))){
			if (formFieldValues.contractUnionScheduleId != null && formFieldValues.contractUnionScheduleId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
	
	isContractUnionScheduleValid : function(nfGuaranteeHrs, cbHideGuaranteeHrs, cbOnCallInd,
			cbPaySameAsNonExempt, cbPayGoldOTOnly, cbPayMP, cbPayNP, cbPayRV, cbPayLD,
			cbVenueMaintCostcodeTime, venueMaintCostcodeValue) {
		if(nfGuaranteeHrs.getValue() < 1.0 && cbHideGuaranteeHrs.getValue()) {
			Helper.showMessage('Error','If you set "Hide Guarantee Hrs", you must enter "Guarantee Hrs"',null,Ext.MessageBox.ERROR);
			nfGuaranteeHrs.focus();
			return false;
		}
		if(cbOnCallInd.getValue()) {
			if(cbPaySameAsNonExempt.getValue() 
					&& (cbPayGoldOTOnly.getValue() || cbPayMP.getValue() 
							|| cbPayNP.getValue() || cbPayRV.getValue() || cbPayLD.getValue())) {
				Helper.showMessage('Error','Pay Same as Non Exempt is mutually exclusive with all other On Call options',null,Ext.MessageBox.ERROR);
				return false;
			}
		}
		if(venueMaintCostcodeValue.getValue()) {
			if(venueMaintCostcodeValue.getValue().length <= 0) {
				Helper.showMessage('Error','Venue Maint Costcode Value must be entered',null,Ext.MessageBox.ERROR);
				venueMaintCostcodeValue.focus();
				return false;
			}
		}
		return true;
	},
	onCallIndChange : function(field){
		if(field.getValue()){
			this.lookupReference('cbPaySameAsNonExempt').enable();
			this.lookupReference('cbPayGoldOTOnly').enable();
			this.lookupReference('cbPayMP').enable();
			this.lookupReference('cbPayNP').enable();
			this.lookupReference('cbPayRV').enable();
			this.lookupReference('cbPayLD').enable();
		} else {
			this.lookupReference('cbPaySameAsNonExempt').disable();
			this.lookupReference('cbPaySameAsNonExempt').setValue(false);
			this.lookupReference('cbPayGoldOTOnly').disable();
			this.lookupReference('cbPayGoldOTOnly').setValue(false);
			this.lookupReference('cbPayMP').disable();
			this.lookupReference('cbPayMP').setValue(false);
			this.lookupReference('cbPayNP').disable();
			this.lookupReference('cbPayNP').setValue(false);
			this.lookupReference('cbPayRV').disable();
			this.lookupReference('cbPayRV').setValue(false);
			this.lookupReference('cbPayLD').disable();	
			this.lookupReference('cbPayLD').setValue("");
		}
		
	},
	//Based on combo slection some checkbox is enable and disabled
	onTimeCardTypeComboSelect : function(cmb, record, eOpts) {
		var timeCardType = cmb.getValue();
		if (timeCardType == 'VENUE') {
			this.lookupReference('cbVenueHighTime').enable();
			this.lookupReference('cbVenueRiggingTime').enable();
			this.lookupReference('cbVenueConstTime').enable();
			this.lookupReference('cbVenueLoadingTime').enable();
			this.lookupReference('cbVenueMaintCostcodeTime').enable();
			this.lookupReference('venueMaintCostcodeValue').enable();	
			this.lookupReference('cbVenueJobTitleDaySplit').enable();
		}
		else  {
			this.lookupReference('cbVenueHighTime').disable();
			this.lookupReference('cbVenueHighTime').setValue(false);
			this.lookupReference('cbVenueRiggingTime').disable();
			this.lookupReference('cbVenueRiggingTime').setValue(false);
			this.lookupReference('cbVenueConstTime').disable();
			this.lookupReference('cbVenueConstTime').setValue(false);
			this.lookupReference('cbVenueLoadingTime').disable();
			this.lookupReference('cbVenueLoadingTime').setValue(false);
			this.lookupReference('cbVenueMaintCostcodeTime').disable();
			this.lookupReference('cbVenueMaintCostcodeTime').setValue(false);
			this.lookupReference('venueMaintCostcodeValue').disable();	
			this.lookupReference('venueMaintCostcodeValue').setValue("");
			this.lookupReference('cbVenueJobTitleDaySplit').disable();
			this.lookupReference('cbVenueJobTitleDaySplit').setValue(false);
		}
	},
	
	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractNameCmb = this.lookupReference('contractNameCombo');
		var unionLocalStore = this.getStore('setupContractUnionLocals');
		unionLocalStore.removeAll();
		me.lookupReference('unionLocalCombo').clearValue();
		if (contractNameCmb.getValue()) {
			//To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records, operation, success){
				if(success) {
					//clear store of grid
					me.getStore('setupContractUnionSchedules').removeAll();
					// reset form value
					me.lookupReference('contractUnionScheduleForm').reset();
					if(unionLocalStore.getCount() == 0) {
						me.lookupReference('unionLocalCombo').select(unionLocalStore.first().data.contractUnionId);
						me.lookupReference('unionLocalCombo').fireEvent('select');
					}
				}
			});
		}
	},
	onUnionLocalSelect : function(cmb, rec, eOpts) {
		var contractUnionCmb = this.lookupReference('unionLocalCombo');
		var contractUnionScheduleStore = this.getStore('setupContractUnionSchedules');
		//clear store of grid
		contractUnionScheduleStore.removeAll();
		// reset form value
		this.lookupReference('contractUnionScheduleForm').reset();
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load();

			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
				if (saveBtn) {
					// enabling save button
					saveBtn.setDisabled(false);
				}
			}
		},
	// used this viewmodel initialization function to disable the save button when viewmodel is initializing
	initViewModel : function(viewModel) { 
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
