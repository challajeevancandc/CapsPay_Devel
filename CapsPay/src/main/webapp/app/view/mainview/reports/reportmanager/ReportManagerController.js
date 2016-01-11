/**
* view controller of ReportManager view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.reports.reportmanager.ReportManagerController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.reports-reportmanager-viewctrl'
    	
    	
});
