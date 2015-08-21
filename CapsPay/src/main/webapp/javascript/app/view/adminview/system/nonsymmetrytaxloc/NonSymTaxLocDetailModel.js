/**
 * This class is the view model for the NonSymTaxLocation detail view of system
 * section in admin app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytaxloc.NonSymTaxLocDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.system-nonsymtaxloc-viewmodel',
					requires : [ 'CapsPay.model.system.NonSymTaxLoc' ],
					stores : {
						systemNonSymTaxLoc : {
							model : 'CapsPay.model.system.NonSymTaxLoc',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'nonSymmetryTaxLocationController/getNonSymmetryTaxLocationList',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						}
					}

				});