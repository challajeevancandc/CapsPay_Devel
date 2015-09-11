/**
 * This class is the view model for the NonSymTaxLocation detail view of system
 * section in admin app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytaxlocation.NonSymmetryTaxLocationModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.system-nonsymmetrytaxlocation-viewmodel',
					requires : [ 'CapsPay.model.system.NonSymmetryTaxLocation' ],
					stores : {
						systemNonSymmetryTaxLocationList : {
							model : 'CapsPay.model.system.NonSymmetryTaxLocation',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'nonSymmetryTaxLocationController/getNonSymmetryTaxLocationList',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						},
						nonSymmetryTaxComboList : {
							model : 'CapsPay.model.system.NonSymmetryTaxLocation',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'nonSymmetryTaxLocationController/getNonSymmetryTaxComboList',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						}
					}

				});