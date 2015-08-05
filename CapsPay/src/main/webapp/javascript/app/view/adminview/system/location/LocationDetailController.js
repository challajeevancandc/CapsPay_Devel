/**
* view controller of system's location view
* @author kshahu
*/

Ext.define('CapsPay.view.adminview.system.location.LocationDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-location-viewctrl'
});
