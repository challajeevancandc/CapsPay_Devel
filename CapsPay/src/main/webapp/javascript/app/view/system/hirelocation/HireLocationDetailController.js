/**
* view controller of system's hire location view
*/

Ext.define('CapsPay.view.system.hirelocation.HireLocationDetailController', {
    extend: 'Ext.app.ViewController',
  /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
//    mixins:['CapsPay.util.CommonToolbarFn'],
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.hirelocationviewctrl'

});
