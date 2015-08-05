/**
* view controller of system's W/c Mapping view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.wcmapping.WcMappingDetailController', {
    extend: 'Ext.app.ViewController',
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-wcmapping-viewctrl',
    
    onContractTypeSelect:function(cmb,rec,eOpts){
    	var store=this.getStore('systemWcTypeList');    	
    	//reload records based upon id selection
    	Helper.getStoreRecordsBasedUponId(store,cmb);	 	
    },
    
    onWorkCompTypeSelect:function(cmb,rec,eOpts){
    	var store=this.getStore('systemWcMappingList');    	
    	//reload records based upon id selection
    	Helper.getStoreRecordsBasedUponId(store,cmb);	 	
    }
});
