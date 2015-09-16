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
						fringeRuleList : {
							model : 'CapsPay.model.setup.Union',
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
						dayKeyList : {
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
						fringeLineList : {
							model : 'CapsPay.model.setup.Union',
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
						mapTypeList : {
							model : 'CapsPay.model.setup.Union',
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