/**
 * view controller of setup's contract-union-schedule detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionschedules.ContractUnionScheduleDetailController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-contractunionschedule-viewctrl',
	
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
