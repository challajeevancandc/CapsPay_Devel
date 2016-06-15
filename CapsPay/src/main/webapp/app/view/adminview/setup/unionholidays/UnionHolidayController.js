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
		var me = this;
		var contractNameCmb = me.lookupReference('gridContractNameCmb');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		me.lookupReference('gridContractUnoinLocalCmb').clearValue();
		if (contractNameCmb.getValue()) {
			
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records, operation, success) {
				if(success) {
					//clear store of grid
					me.getStore('setupUnionHolidaysList').removeAll();
					// reset form value
					me.lookupReference('unionHolidayForm').reset();
				}
			});
		}
		
		if (contractNameCmb.getValue()) {
			me.getHolidays(false);
		}
	},
	
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.getHolidays(true);
	},
	
	onRefreshBtnClick : function() {
		var me = this;
		me.lookupReference('unionHolidayForm').reset();
		me.refreshCombosInView();
		var unionLocalId = me.lookupReference('gridContractUnoinLocalCmb').getRawValue();
		me.lookupReference('unionHolidayGrid').getStore().removeAll();
		if (unionLocalId != '' && unionLocalId.length > 0) {
			me.getHolidays(true);
		} else {
			me.getHolidays(false);
		}
	},
	
	getHolidays : function (isUnion) {
		var me = this;
		var contractNameCmb = me.lookupReference('gridContractNameCmb');
		var unionHolidayStore = me.getStore('setupUnionHolidaysList');
		var unionLocalId = 0;
		
		if (isUnion) {
			unionLocalId = me.lookupReference('gridContractUnoinLocalCmb').getValue();
		} else {
			unionLocalId = 0;
		}
		
		// To populate Contract Union Schedule List based on UnionLocalId
		unionHolidayStore.getProxy().setExtraParams({
			'contractId' : contractNameCmb.getValue(),
			'unionLocalId' : unionLocalId
		});
		unionHolidayStore.load();
		//Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var isAddGrp1Btn = Ext.ComponentQuery.query('button[text="Add Grp 1"]', me.getView())[0];
		var isAddGrp2Btn = Ext.ComponentQuery.query('button[text="Add Grp 2"]', me.getView())[0];
		var isAddGrp3Btn = Ext.ComponentQuery.query('button[text="Add Grp 3"]', me.getView())[0];
		if (saveBtn) {
			//enabling save button
			saveBtn.setDisabled(false);
		}
		if (isAddGrp1Btn) {
			isAddGrp1Btn.setDisabled(false);
		}
		if (isAddGrp2Btn) {
			isAddGrp2Btn.setDisabled(false);
		}
		if (isAddGrp3Btn) {
			isAddGrp3Btn.setDisabled(false);
		}
	},
	
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('unionHolidayForm');
		this.currentGrid = this.lookupReference('unionHolidayGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractId = this.lookupReference('gridContractNameCmb').getValue();
		formFieldValues.unionLocalId = this.lookupReference('gridContractUnoinLocalCmb').getValue();
		formFieldValues.holidayCode = this.lookupReference('cmbHolidayName').getRawValue();
		formFieldValues.holidayName = this.lookupReference('cmbHolidayName').getSelectedRecord().get('holidayName');
		// update the record
		if (formFieldValues.unionHolidayId != null && formFieldValues.unionHolidayId != '') { 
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
		this.disableButtons();
	},
		
	disableButtons : function() {
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var isAddGrp1Btn = Ext.ComponentQuery.query('button[text="Add Grp 1"]', me.getView())[0];
		var isAddGrp2Btn = Ext.ComponentQuery.query('button[text="Add Grp 2"]', me.getView())[0];
		var isAddGrp3Btn = Ext.ComponentQuery.query('button[text="Add Grp 3"]', me.getView())[0];
		
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
		if (isAddGrp1Btn != undefined) {
			isAddGrp1Btn.setDisabled(true);
		}
		if (isAddGrp2Btn != undefined) {
			isAddGrp2Btn.setDisabled(true);
		}
		if (isAddGrp3Btn != undefined) {
			isAddGrp3Btn.setDisabled(true);
		}
	},
	
	onAddGrp1BtnClick : function(btn) {
		this.loadHolidayGroup(1);
	},
	onAddGrp2BtnClick : function(btn) {
		this.loadHolidayGroup(2);
	},
	onAddGrp3BtnClick : function(btn) {
		this.loadHolidayGroup(3);
	},
	
	loadHolidayGroup : function(groupValue) {
		var me = this;
		var params = {
				contractId : me.lookupReference('gridContractNameCmb').getValue(),
				unionLocalId : me.lookupReference('gridContractUnoinLocalCmb').getValue(),
				holidayGroup : groupValue
		};
		Helper.sendAjaxRequest(me,'unionHolidayController/addHolidayGroup',params, me.lookupReference('unionHolidayForm'),me.lookupReference('unionHolidayGrid'),true,"");
	}

});
