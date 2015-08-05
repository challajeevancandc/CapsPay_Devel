/**
* view controller of ClientEmployees view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.client.clientemployees.ClientEmployeesController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.client-clientemployees-viewctrl'
});
