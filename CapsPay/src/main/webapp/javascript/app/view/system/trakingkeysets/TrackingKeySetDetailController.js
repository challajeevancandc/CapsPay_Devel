/**
* view controller of system's trakingkeyset view
* @author svangara
*/

Ext.define('CapsPay.view.system.trakingkeysets.TrackingKeySetDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.trakingkeysetviewctrl',
    onTrakingKeySetSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord !=undefined){
    		//Getting the form Object
    		var trackingKeySetForm=this.lookupReference('trakingkeysetform');
    		trackingKeySetForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(trackingKeySetForm);
    	}
    }
});
