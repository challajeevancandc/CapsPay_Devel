/**
 *Eor - Tax Payment detail ViewController.
 *@author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.taxpayments.TaxPaymentDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.eor-taxpaymentdetail-viewctrl'
});
