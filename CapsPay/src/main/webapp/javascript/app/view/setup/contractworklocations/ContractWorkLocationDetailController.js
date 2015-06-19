/**
 * set up contract work locations detail view controller
 * @author kshahu
 * */

Ext.define('CapsPay.view.setup.contractworklocations.ContractWorkLocationDetailController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.setupcontractworklocationsdetailctrl',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    onContractWorkLocationSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined){
    		//Getting the form Object
    		var contractWorkLocationForm=this.lookupReference('setupcontractworklocationform');
    		contractWorkLocationForm.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(contractWorkLocationForm);
    	}
    },
    
    onWorkLocationNameSelect:function(field,newValue,oldValue){
    	debugger;
    	var selectedContractId=this.lookupReference('gridComboItemId').getValue();
		this.lookupReference('relatedContractId').setValue(selectedContractId);
    	this.lookupReference('locCode').setValue(field.getSelectedRecord().get('locCode'));
    },
    onContractSelect:function(cmb,rec,eOpts){
    	var val = cmb.getValue();
    	var store=this.getStore('setupContractWorkLocationsList');
    	var proxy =store.getProxy();
    	// delete existing params and add new extra params to store
		delete(proxy.extraParams[cmb.valueField]);
		if (store.lastOptions && store.lastOptions.params) {
			delete(proxy.lastOptions.params[cmb.valueField]);
		}
		if(val!='' && val!=undefined) {
			proxy.extraParams[cmb.valueField] = val;
		}

		// reload store
		store.load();
		var selectedContractId=this.lookupReference('gridComboItemId').getValue();
		this.lookupReference('relatedContractId').setValue(selectedContractId);
		//Searching the save button
	 	var saveBtn=Ext.ComponentQuery.query('button[text="Save"]',cmb.up('tabpanel').getActiveTab())[0];
	 	if(saveBtn){
			//enabling save button
			 saveBtn.setDisabled(false);
		}
    },
    initViewModel:function( viewModel ){ //used this viewmodel initialization function to disable the save button when viewmodel is initializing
    	var saveBtn=Ext.ComponentQuery.query('button[text="Save"]',this.getView())[0];
    	if(saveBtn != undefined)
    	saveBtn.setDisabled(true);
    }

});
