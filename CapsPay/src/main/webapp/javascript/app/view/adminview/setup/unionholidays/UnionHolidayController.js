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
		var contractUnionCmb = this.lookupReference('gridContractUnoinLocalCmb');
		var UnionHolidayStore = this.getStore('setupUnionHolidaysList');
		
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			UnionHolidayStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			UnionHolidayStore.load();
			//Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
			if (saveBtn) {
				//enabling save button
				saveBtn.setDisabled(false);
			}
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
