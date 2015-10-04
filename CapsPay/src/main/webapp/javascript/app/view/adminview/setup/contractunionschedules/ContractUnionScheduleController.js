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
		var formFieldValues = this.currentForm.getValues();
		if(this.currentForm.isValid() && this.isContractUnionScheduleValid(this.lookupReference('nfGuaranteeHrs'),
				this.lookupReference('cbHideGuaranteeHrs'),this.lookupReference('cbOnCallInd'),
				this.lookupReference('cbPaySameAsNonExempt'),this.lookupReference('cbPayGoldOTOnly'),
				this.lookupReference('cbPayMP'),this.lookupReference('cbPayNP'),
				this.lookupReference('cbPayRV'),this.lookupReference('cbPayLD'),
				this.lookupReference('cbVenueMaintCostcodeTime'),this.lookupReference('cbVenueMaintCostcodeValue'))){
			if (formFieldValues.contractUnionScheduleId != null && formFieldValues.contractUnionScheduleId != '') { // update the record
				this.saveFormDetails(this
						.lookupReference('contractUnionScheduleGrid'),
						this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this
						.lookupReference('contractUnionScheduleGrid'),
						this.currentForm, formFieldValues, false);
			}
		}
	},
	
	isContractUnionScheduleValid : function(nfGuaranteeHrs, cbHideGuaranteeHrs, cbOnCallInd,
			cbPaySameAsNonExempt, cbPayGoldOTOnly, cbPayMP, cbPayNP, cbPayRV, cbPayLD,
			cbVenueMaintCostcodeTime, cbVenueMaintCostcodeValue) {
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
		if(cbVenueMaintCostcodeTime.getValue()) {
			if(cbVenueMaintCostcodeValue.getValue().length <= 0) {
				Helper.showMessage('Error','Venue Maint Costcode Value must be entered',null,Ext.MessageBox.ERROR);
				cbVenueMaintCostcodeValue.focus();
				return false;
			}
		}
		return true;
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
			this.lookupReference('cbVenueMaintCostcodeValue').enable();	//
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
			
			this.lookupReference('cbVenueMaintCostcodeValue').disable();	//
			this.lookupReference('cbVenueMaintCostcodeValue').setValue("");	//
			
			this.lookupReference('cbVenueJobTitleDaySplit').disable();
			this.lookupReference('cbVenueJobTitleDaySplit').setValue(false);
		}
	},
	
	onContractSelect : function(cmb, rec, eOpts) {
		var contractNameCmb = this.lookupReference('contractNameCombo');
		var unionLocalStore = this.getStore('setupContractUnionLocals');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load();
		}
	/*
		var store = this.getStore('setupContractUnionLocals');
		// reload contract union schedule  store based upon contract selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query(
				'button[text="Save"]', cmb.up('tabpanel')
						.getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	*/},
	onUnionLocalSelect : function(cmb, rec, eOpts) {
		var contractUnionCmb = this.lookupReference('unionLocalCombo');
		var contractUnionBenefitStore = this.getStore('setupContractUnionSchedules');
		
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Benefit List based on UnionLocalId
			contractUnionBenefitStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionBenefitStore.load();

			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
			}
		},
	// used this viewmodel initialization function to disable the save
	// button when
	// viewmodel is
	// initializing
	initViewModel : function(viewModel) { 
		var saveBtn = Ext.ComponentQuery.query(
				'button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
