/**
* view controller of system's PayTypeMapping view
* @author svangara
*/

Ext.define('CapsPay.view.system.paytypemapping.PayTypeMappingDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.paytypemappingviewctrl',
    onPayTypeMappingSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord != undefined){
    		//Getting the form Object
    		var payTypeMappingForm=this.lookupReference('paytypemappingform');
    		payTypeMappingForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(payTypeMappingForm);
    	}
    }
});
