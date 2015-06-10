/**
* view controller of system's NonSymTaxLocation view
* @author svangara
*/

Ext.define('CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.nonsymtaxlocviewctrl',
    onNonSymTaxLocSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('nonsymtaxlocform').loadRecord(selectedRecord[0]);
    }
});
