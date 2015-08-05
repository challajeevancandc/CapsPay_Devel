/**
* view controller of MonthlyWageCount view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCountController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.inquiry-monthlywagecount-viewctrl'

});
