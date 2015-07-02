/**
* view controller of system's W/c Mapping view
* @author svangara
*/

Ext.define('CapsPay.view.system.wcmapping.WcMappingDetailController', {
    extend: 'Ext.app.ViewController',
//    mixins:['CapsPay.util.CommonToolbarFn'],
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.wcmappingviewctrl',
    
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
