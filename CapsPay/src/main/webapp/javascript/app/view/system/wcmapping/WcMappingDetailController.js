/**
* view controller of system's W/c Mapping view
* @author svangara
*/

Ext.define('CapsPay.view.system.wcmapping.WcMappingDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.wcmappingviewctrl',
    onWcMappingSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('wcmappingform').loadRecord(selectedRecord[0]);
    },
    
    onContractTypeSelect:function(cmb,rec,eOpts){
    	var store=this.getStore('systemWcTypeList');    	
    	//reload records based upon id selection
    	Helper.getStoreRecordsBasedUponId(store,cmb);
    	//this.lookupReference('workCompCmb').bindStore(store);
		var selectedContractId=this.lookupReference('ComboContractTypeItemId').getValue();
//		this.lookupReference('relatedContractType').setValue(selectedContractId);
	 	
    },
});
