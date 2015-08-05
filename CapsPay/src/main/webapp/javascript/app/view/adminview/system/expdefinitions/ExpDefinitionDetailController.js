/**
* view controller of system's ExpDefinition view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.expdefinitions.ExpDefinitionDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-expdefinition-viewctrl'
});
