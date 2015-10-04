/**
 * This class is the view model for the PayTypeMapping detail view of system
 * section in admin app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.paytypemapping.PayTypeMappingModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.system-paytypemapping-viewmodel',
					requires : [ 'CapsPay.model.system.PayTypeMapping' ],
					stores : {
						systemPayTypeMapping : {
							model : 'CapsPay.model.system.PayTypeMapping',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'payTypeMappingController/getPayTypeMappingList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						// for Day Number Combo List
						dayNumberComboList : {
							fields : [ 'locationLevel', 'description' ],
							data : [ {
								"dayNumber" : "",
								"description" : ""
							}, {
								"dayNumber" : "5",
								"description" : "Days 1 - 5"
							}, {
								"dayNumber" : "5x",
								"description" : "Day 5"
							}, {
								"dayNumber" : "6",
								"description" : "Day 6"
							}, 
							{
								"dayNumber" : "7",
								"description" : "Day 7"
							}
							]
						},
						
						contractList : {
							model : 'CapsPay.model.setup.Contracts',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractController/getContractComboList',
								extraParams : {
									filterByParam : 'deleted',
									orderByParam1 : 'contractName',
									orderByParam2 : 'contractType'

								},
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						// for include Gold Hrs Combo list
						includeGoldHrsInWeeklyGtyList : {
							fields : [ 'includeGoldHrsInWeeklyGty', 'description' ],
							data : [ {
								"includeGoldHrsInWeeklyGty" : "N",
								"description" : "Client Flag is Off"
							}, {
								"includeGoldHrsInWeeklyGty" : "Y",
								"description" : "Client Flag is On"
							}
							//...
							]
						}
					}

				});