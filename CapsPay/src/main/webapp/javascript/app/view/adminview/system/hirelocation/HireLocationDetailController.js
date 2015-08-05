/**
* view controller of system's hire location view
*/

Ext.define('CapsPay.view.adminview.system.hirelocation.HireLocationDetailController', {
    extend: 'Ext.app.ViewController',
  /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.system-hirelocation-viewctrl'

});
