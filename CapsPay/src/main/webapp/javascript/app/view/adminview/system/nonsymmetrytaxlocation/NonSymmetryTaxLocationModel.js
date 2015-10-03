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
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'nonSymmetryTaxLocationController/getNonSymmetryTaxLocationList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						nonSymmetryTaxComboList : {
							model : 'CapsPay.model.system.NonSymmetryTax',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'nonSymmetryTaxController/getNonSymmetryTaxList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						
						// for location Level Combo List
						locationLevelComboList : {
							fields : [ 'locationLevel', 'description' ],
							data : [ {
								"locationLevel" : "0",
								"description" : "Locality (Location Name)"
							}, {
								"locationLevel" : "1",
								"description" : "Locality (Geocode)"
							}, {
								"locationLevel" : "2",
								"description" : "City"
							}, {
								"locationLevel" : "3",
								"description" : "County"
							}, 
//							{
//								"locationLevel" : "4",
//								"description" : "Municipality"
//							}, {
//								"locationLevel" : "5",
//								"description" : "School District"
//							}, {
//								"locationLevel" : "6",
//								"description" : "Transit"
//							}, 
							{
								"locationLevel" : "7",
								"description" : "Tax Code"
							}
							// ...
							]
						},
					}

				});