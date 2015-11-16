/**
 * Client - Client Fringe Mapping form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'client-clientfringemappingform',
					bodyPadding : '5 10 5 10',
					autoScroll : true,
					layout : {
						type : 'anchor',
						align : 'stretch',
						pack : 'start'
					},
					fieldDefaults :{
						labelSeparator : ''
					},
					defaults : {
						labelWidth : 90,
						anchor : '100%'
//						maxWidth : 700
					},
					items : [
							/* hidden field is used to save the form */
							{
								xtype : 'customtextfield',
								fieldLabel : 'Fringe Mapping Id',
								hidden : true,
								name : 'clientFringeMappingId'
							},
							{
								xtype : 'customtextfield',
								fieldLabel : 'UpdateCount',
								hidden : true,
								name : 'updateCount'
							},
							/* eof the hidden field */
							{
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Fringe Line',
								bind : {
									store : '{fringeLineComboList}'
								},
								listConfig : {
									minWidth : 300
								},
								maxWidth : 400,
								allowBlank : false,
								forceSelection : true,
								valueField : 'fringeTypeId',
								displayField : 'fringeType',
								reference : 'cmbFringeLine',
								queryMode : 'local',
								name : 'fringeTypeId'
							},
							{
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Day Keys',
								bind : {
									store : '{dayKeyComboList}'
								},
								listConfig : {
									minWidth : 400
								},
								maxWidth : 400,
								allowBlank : false,
								forceSelection : true,
								valueField : 'dayKeys',
								displayField : 'name',
								queryMode : 'local',
								reference : 'cmbDayKeys',
								name : 'dayKeys',
								listeners : {
									change : 'onDayKeySelect'
								}
							},
							{
								xtype : 'container',
								defaults : {
									padding : '10 0 0 0'
								},
								layout : {
									type : 'column',
									pack : 'start'
								},
								defaults:{
									hidden:false
								},
								items : [ {
									// columnWidth:.25,
									xtype : 'displayfield',
									fieldLabel : 'Range',
//									labelStyle : 'visibility:hidden',
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'label',
									text : 'Tk1'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk2'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk3'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk4'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk5'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk6'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk7'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk8'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk9'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk10'
								}]
							},
							{
								xtype : 'container',
								reference : 'fromRangeNumberField',
								defaults : {
//									padding : '0 0 0 10'
								},
								layout : {
									type : 'column',
									pack : 'start'
								},
								defaults:{
									hidden:false
								},
								items : [ {
									// columnWidth:.10,
									xtype : 'displayfield',
									fieldLabel : 'From',
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
//									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk1From',
									name : 'tk1From'
										
								}, {
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk2From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk3From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk4From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk5From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk6From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk7From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk8From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk9From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk10From'
								}]
							},
							{
								xtype : 'container',
								reference : 'toRangeNumberField',
								defaults : {
//									padding : '0 0 0 10'
								},
								layout : {
									type : 'column',
									pack : 'start'
								},
								defaults:{
									hidden:false
								},
								items : [ {
									// columnWidth:.10,
									xtype : 'displayfield',
									fieldLabel : 'To',
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
//									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk1To',
									name : 'tk1To'
								}, {
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk2To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk3To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk4To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk5To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk6To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk7To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk8To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk9To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									name : 'tk10To'
								}]
							},
							{
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'MapType',
								bind : {
									store : '{mapTypeComboList}'
								},
								listConfig : {
									minWidth : 400
								},
								maxWidth : 400,
								padding : '5 0 0 0',
								allowBlank : false,
								forceSelection : true,
								valueField : 'mapType',
								reference : 'cmbMapType',
								displayField : 'name',
								queryMode : 'local',
								name : 'mapType',
								listeners : {
									change : 'onMapTypeSelect'
								}
							},
							{
								xtype : 'container',
								defaults : {
									padding : '10 0 0 0'
								},
								layout : {
									type : 'column',
									pack : 'start'
								},
								defaults:{
									hidden:false
								},
								items : [ {
									// columnWidth:.25,
									xtype : 'displayfield',
									fieldLabel : 'Blank',
									labelStyle : 'visibility:hidden',
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'label',
									text : 'Tk1'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk2'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk3'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk4'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk5'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk6'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk7'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk8'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk9'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									text : 'Tk10'
								}]
							},
							{
								xtype : 'container',
								defaults : {
//									padding : '0 0 0 10'
								},
								defaults:{
									hidden:false
								},
								layout : {
									type : 'column',
									pack : 'start'
								},
								items : [ {
									// columnWidth:.10,
									xtype : 'displayfield',
									fieldLabel : 'Value',
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
//									padding : '0 0 0 5',
									maxLength : 20,
									allowBlank : false,
									reference : 'txtTk1Val',
									name : 'tk1Val'
								}, {
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk2Val',
									name : 'tk2Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk3Val',
									name : 'tk3Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk4Val',
									name : 'tk4Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk5Val',
									name : 'tk5Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk6Val',
									name : 'tk6Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk7Val',
									name : 'tk7Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk8Val',
									name : 'tk8Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk9Val',
									name : 'tk9Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'txtTk10Val',
									name : 'tk10Val'
								}]
							},
							{
								xtype : 'displayfield',
								reference : 'maskInfoDspField',
								hidden : true,
								value : '# = copy char from days costcode, $ = entire days costcode, anything else is literal value'
							},
							{
								xtype : 'container',
								layout : 'hbox',
								padding : '5 5 0 0',
								items : [ {
									xtype : 'displayfield',
									fieldLabel : 'Last updated By'
								}, {
									xtype : 'displayfield',
									name : 'userId'
								}, {
									xtype : 'displayfield',
									labelSeparator : '',
									margin : '0 0 0 10',
									labelWidth : 15,
									fieldLabel : ' @ '
								}, {
									xtype : 'displayfield',
									margin : '0 0 0 10',
									name : 'updateDatetime'
								} ]
							} ]

				});