/**
* view controller of system's hire location view
*/

Ext.define('CapsPay.view.system.hireloc.HireLocDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.hirelocationviewctrl',
    onHireLocationSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('hirelocform').loadRecord(selectedRecord[0]);
    }
});
