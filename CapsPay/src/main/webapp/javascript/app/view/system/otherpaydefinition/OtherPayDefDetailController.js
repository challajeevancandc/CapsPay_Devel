/**
* view controller of system's Other Pay Definition view
* @author svangara
*/

Ext.define('CapsPay.view.system.otherpaydefinition.OtherPayDefDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-otherpaydef-viewctrl'
});
