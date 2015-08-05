/**
* view controller of system's trackingkeyset view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.trackingkeysets.TrackingKeySetDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-trackingkeyset-viewctrl'

});
