/**
* view controller of system's PayTypeMapping view
* @author svangara
*/

Ext.define('CapsPay.view.system.paytypemapping.PayTypeMappingDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.paytypemappingviewctrl',
    onPayTypeMappingSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined){
    		//Getting the form Object
    		var formObj=this.lookupReference('paytypemappingform');
    		formObj.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(formObj);
    	}
    }
});
