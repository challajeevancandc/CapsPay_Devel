/**
 * Client - Client Fringe Mapping detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientfringemappingdetail-viewmodel',
					requires : [ 'CapsPay.model.client.ClientFringeMapping','CapsPay.model.rules.FringeRule',
								'CapsPay.model.rules.FringeType'
					],
					stores : {
						clientFringeMappingList : {
							model : 'CapsPay.model.client.ClientFringeMapping',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'clientFringeMappingController/getAllClientFringeMappingList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						fringeRuleList : {
							model : 'CapsPay.model.rules.FringeRule',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'fringeRuleController/getFringeRuleComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},	
						dayKeyComboList : {
							fields : [ {
								name : 'dayKeys',
								name : 'name'
							} ],
							data : [
									{
										dayKeys : 'All',
										name : 'All - Apply mapping to all days'
									},
									{
										dayKeys : 'Range',
										name : 'Range - Apply mapping if day key is in this range'
									} ]
						},
						fringeLineComboList : {
							model : 'CapsPay.model.rules.FringeType',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'clientFringeMappingController/getFringeLineComboListByFringeRule',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						mapTypeComboList : {
							fields : [ {
								name : 'mapType',
								name : 'name'
							} ],
							data : [
									{
										mapType : 'Mask',
										name : 'Mask - set new values based on key values on day'
									},
									{
										mapType : 'Set',
										name : 'Set - set new values to literal value'
									} ]
						}
					}

				});