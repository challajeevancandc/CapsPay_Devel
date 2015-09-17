/**
 * Client - Client Fringe Mapping detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientfringemappingdetail-viewmodel',
					requires : [ 'CapsPay.model.client.ClientFringeMapping' ],
					stores : {
						clientFringeMappingList : {
							model : 'CapsPay.model.client.ClientFringeMapping',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'clientFringeMappingController/getClientFringeMappingList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						fringeRuleComboList : {
							model : 'CapsPay.model.rules.FringeRule',
							autoLoad : false,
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
								name : 'dayKey',
								name : 'name'
							} ],
							data : [
									{
										dayKey : 'All',
										name : 'All - Apply mapping to all days'
									},
									{
										dayKey : 'Range',
										name : 'Range - Apply mapping if day key is in this range'
									} ]
						},
						fringeLineComboList : {
							model : 'CapsPay.model.rules.FringeRuleLines',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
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