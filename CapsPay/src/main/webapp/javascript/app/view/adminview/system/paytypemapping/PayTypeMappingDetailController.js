/**
* view controller of system's PayTypeMapping view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.paytypemapping.PayTypeMappingDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-paytypemapping-viewctrl'
});
