/**
* view controller of system's NonSymTax view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-nonsymmetrytax-viewctrl',
    requires : ['CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWin'],
    onFindTaxTypeBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWin');
    }
});
