/**
 * set up contract work locations detail view controller
 * @author kshahu
 * */

Ext.define('CapsPay.view.setup.contractworklocations.ContractWorkLocationDetailController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.setupcontractworklocationsdetailctrl',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    onContractWorkLocationSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord!=undefined){
    		//Getting the form Object
    		var contractWorkLocationForm=this.lookupReference('setupcontractworklocationform');
    		contractWorkLocationForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(contractWorkLocationForm);
    	}
    },
    
    onWorkLocationNameSelect:function(field,newValue,oldValue){
    	var selectedContractId=this.lookupReference('gridComboItemId').getValue();
		this.lookupReference('relatedContractId').setValue(selectedContractId);
    	this.lookupReference('locCode').setValue(field.getSelectedRecord().get('locCode'));
    },
    onContractSelect:function(cmb,rec,eOpts){
    	var store=this.getStore('setupContractWorkLocationsList');    	
    	//reload records based upon id selection
    	Helper.getStoreRecordsBasedUponId(store,cmb);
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
