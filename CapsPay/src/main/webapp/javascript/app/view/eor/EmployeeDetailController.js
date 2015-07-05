/**
 *Employee detail view controller
 *@author kshahu
 */
Ext.define('CapsPay.view.eor.EmployeeDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.employeeviewctrl'
});
