/**
* view controller of DuplicatePayments view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePaymentsController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.inquiry-duplicatepayments-viewctrl'

});
