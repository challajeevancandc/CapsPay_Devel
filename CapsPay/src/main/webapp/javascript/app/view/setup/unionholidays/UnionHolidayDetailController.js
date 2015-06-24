/**
 * set up union holiday detail view controller
 * @author kshahu
 * */

Ext.define('CapsPay.view.setup.unionholidays.UnionHolidayDetailController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.setupunionholidaydetailctrl',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    onUnionHolidaySelect:function(view, selectedRecord, item, index, event){
    	if(selectedRecord !=undefined){
    		//Getting the form Object
    		var unionHolidayForm=this.lookupReference('setupunionholidayform');
    		unionHolidayForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(unionHolidayForm);
    	}
    },
    onHolidaySelect:function(field,newValue,oldValue){
    	this.lookupReference('holidayNameCmb').setValue(field.getValue());
    },
    onContractSelect : function(cmb, rec, eOpts) {
		var store = this.getStore('setupContractUnionLocals');
		// reload records based upon id selection
		Helper.getStoreRecordsBasedUponId(store, cmb);
		var selectedContractId = this.lookupReference(
				'gridContractUnionHolidayCmb').getValue();
		// this.lookupReference('relatedContractId').setValue(selectedContractId);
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
