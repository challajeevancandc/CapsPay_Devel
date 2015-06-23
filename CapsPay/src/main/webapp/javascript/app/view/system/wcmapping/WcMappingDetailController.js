/**
* view controller of system's W/c Mapping view
* @author svangara
*/

Ext.define('CapsPay.view.system.wcmapping.WcMappingDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.wcmappingviewctrl',
    onWcMappingSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord!=undefined){
    		//Getting the form Object
    		var wcMappingForm=this.lookupReference('wcmappingform');
    		wcMappingForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(wcMappingForm);
    		
    	}
    },
    
    onContractTypeSelect:function(cmb,rec,eOpts){
    	var store=this.getStore('systemWcTypeList');    	
    	//reload records based upon id selection
    	Helper.getStoreRecordsBasedUponId(store,cmb);
    	//this.lookupReference('workCompCmb').bindStore(store);
		var selectedContractId=this.lookupReference('ComboContractTypeItemId').getValue();
//		this.lookupReference('relatedContractType').setValue(selectedContractId);
	 	
    },
    
    onWorkCompTypeSelect:function(cmb,rec,eOpts){
    	var store=this.getStore('systemWcMappingList');    	
    	//reload records based upon id selection
    	Helper.getStoreRecordsBasedUponId(store,cmb);
    	//this.lookupReference('workCompCmb').bindStore(store);
//		var selectedWorkCompType=this.lookupReference('ComboWorkCompTypeItemId').getValue();
//		this.lookupReference('relatedContractType').setValue(selectedContractId);
	 	
    }
});
