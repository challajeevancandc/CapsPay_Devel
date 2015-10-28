/**
* view controller of AccruedFringes view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.client.accruedfringes.AccruedFringesController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.client-accruedfringes-viewctrl'
});
