/**
 * This is look up table view controller
 * put all handler or listeners login here
 */
Ext.define('CapsPay.view.system.lookuptbl.LookUpTblDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.lookuptblctrl',
    onLookUpTblSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('lookuptblform').loadRecord(selectedRecord[0]);
    }
});
