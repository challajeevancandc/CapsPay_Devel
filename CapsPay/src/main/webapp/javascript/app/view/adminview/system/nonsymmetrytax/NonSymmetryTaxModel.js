/**
 * This class is the view model for the NonSymTaxLocation detail view of system
 * section in admin app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.system-nonsymmetrytax-viewmodel',
					requires : [ 'CapsPay.model.system.NonSymmetryTax' ],
					stores : {
						systemNonSymmetryTaxList : {
							model : 'CapsPay.model.system.NonSymmetryTax',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'nonSymmetryTaxController/getNonSymmetryTaxList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},

						// for Calc By Combo list
						calcByList : {
							fields : [ 'calcByValue', 'calcByDescription' ],
							data : [ {
								"calcByValue" : "P",
								"calcByDescription" : "Percentage"
							}, {
								"calcByValue" : "F",
								"calcByDescription" : "Flat"
							}, {
								"calcByValue" : "H",
								"calcByDescription" : "Hour"
							}
							// ...
							]
						},

						// for Calc On Combo list
						calcOnList : {
							fields : [ 'calcOnValue', 'calcOnDescription' ],
							data : [ {
								"calcOnValue" : "A",
								"calcOnDescription" : "All Locations"
							}, {
								"calcOnValue" : "RS",
								"calcOnDescription" : "Resident State"
							}, {
								"calcOnValue" : "RL",
								"calcOnDescription" : "Resident Locality"
							}, {
								"calcOnValue" : "RC",
								"calcOnDescription" : "Resident City"
							}, {
								"calcOnValue" : "RO",
								"calcOnDescription" : "Resident County"
							}, {
								"calcOnValue" : "NS",
								"calcOnDescription" : "Non Resident State"
							}, {
								"calcOnValue" : "NL",
								"calcOnDescription" : "Non Resident Locality"
							}, {
								"calcOnValue" : "NC",
								"calcOnDescription" : "Non Resident City"
							}, {
								"calcOnValue" : "NO",
								"calcOnDescription" : "Non Resident County"
							}
							// ...
							]
						},

						symmetryTaxTypelist : {
							model : 'CapsPay.model.system.NonSymmetryTax',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						},

						employeeTypelist : {
							model : 'CapsPay.model.system.NonSymmetryTax',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						},

						workersComplist : {
							model : 'CapsPay.model.system.NonSymmetryTax',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						},

						symmetryClientlist : {
							model : 'CapsPay.model.system.NonSymmetryTax',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						}
					}

				});