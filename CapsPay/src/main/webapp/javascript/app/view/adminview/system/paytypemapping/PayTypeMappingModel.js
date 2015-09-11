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
								url : 'paytypeMappingController/getPayTypeMappingList',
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