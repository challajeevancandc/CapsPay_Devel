/**
* view controller of system's ExpenseDefinition view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-expensedefinition-viewctrl'
});
