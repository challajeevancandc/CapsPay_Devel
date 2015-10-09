/**
 * set up union holiday detail view controller
 * @author kshahu
 * */

Ext.define('CapsPay.view.adminview.setup.unionholidays.UnionHolidayController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-unionholiday-viewctrl',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	onHolidaySelect : function(field, newValue, oldValue) {
		this.lookupReference('cmbHolidayName').setValue(field.getValue());
	},
	onContractSelect : function(cmb, rec, eOpts) {
		var contractNameCmb = this.lookupReference('gridContractNameCmb');
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load();
		}
	},
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var contractNameCmb = this.lookupReference('gridContractNameCmb');
		var unionLocalId = cmb.getSelectedRecord().get('unionLocalId');
		this.lookupReference('txtUnionLocalId').setValue(rec.get('unionLocalId'));
		var unionHolidayStore = this.getStore('setupUnionHolidaysList');
		
		if (unionLocalId) {
			// To populate Contract Union Schedule List based on UnionLocalId
			unionHolidayStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue(),
				'unionLocalId' : unionLocalId
			});
			unionHolidayStore.load();
			//Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
			if (saveBtn) {
				//enabling save button
				saveBtn.setDisabled(false);
			}
		}
	},
	
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		debugger;
		this.currentForm = this.lookupReference('unionHolidayForm');
		this.currentGrid = this.lookupReference('unionHolidayGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractId = this.lookupReference('gridContractNameCmb').getValue();
		// update the record
		if (formFieldValues.contractUnionScheduleOccupationScaleId != null && formFieldValues.contractUnionScheduleOccupationScaleId != '') { 
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	
	},
	
	// used this viewmodel initialization function to disable the save
	// button when
	// viewmodel is
	// initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this
				.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	onAddGrp1BtnClick : function(btn) {

	},
	onAddGrp2BtnClick : function(btn) {

	},
	onAddGrp3BtnClick : function(btn) {

	}

});
