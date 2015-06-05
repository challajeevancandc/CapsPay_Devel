/**
 * This class is the main view for the application. It is specified in app.js as the
 * "autoCreateViewport" property. That setting automatically applies the "viewport"
 * plugin to promote that instance of this class to the body element.
 *
 * TODO - Replace this content of this view to suite the needs of your application.
 */
Ext.define('CapsPay.view.eor.EmployeeDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.employeeviewctrl',
    onEmployeeSelect:function(selModl,selectedRecord,eOpt){
    	this.lookupReference('employeeform').loadRecord(selectedRecord[0]);
    }
});
