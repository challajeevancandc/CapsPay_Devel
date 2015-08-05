/**
* view controller of Batch view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.inquiry.batch.BatchController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.inquiry-batch-viewctrl'

});
