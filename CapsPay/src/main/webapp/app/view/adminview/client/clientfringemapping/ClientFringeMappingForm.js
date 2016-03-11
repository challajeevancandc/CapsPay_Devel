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
									reference : 'tk1Range',
									text : 'Tk1'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk2Range',
									text : 'Tk2'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk3Range',
									text : 'Tk3'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk4Range',
									text : 'Tk4'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk5Range',
									text : 'Tk5'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk6Range',
									text : 'Tk6'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk7Range',
									text : 'Tk7'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk8Range',
									text : 'Tk8'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk9Range',
									text : 'Tk9'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk10Range',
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
									maxLength : 20,
									reference : 'tk1From',
									name : 'tk1From'
										
								}, {
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk2From',
									name : 'tk2From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk3From',
									name : 'tk3From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk4From',
									name : 'tk4From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk5From',
									name : 'tk5From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk6From',
									name : 'tk6From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk7From',
									name : 'tk7From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk8From',
									name : 'tk8From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk9From',
									name : 'tk9From'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk10From',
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
									reference : 'tk1To',
									name : 'tk1To'
								}, {
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk2To',
									name : 'tk2To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk3To',
									name : 'tk3To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk4To',
									name : 'tk4To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk5To',
									name : 'tk5To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk6To',
									name : 'tk6To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk7To',
									name : 'tk7To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk8To',
									name : 'tk8To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk9To',
									name : 'tk9To'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk10To',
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
									reference : 'tk1Name',
									text : 'Tk1'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk2Name',
									text : 'Tk2'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk3Name',
									text : 'Tk3'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk4Name',
									text : 'Tk4'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk5Name',
									text : 'Tk5'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk6Name',
									text : 'Tk6'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk7Name',
									text : 'Tk7'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk8Name',
									text : 'Tk8'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk9Name',
									text : 'Tk9'
								}, {
									columnWidth : .08,
									xtype : 'label',
									margin : '0 0 0 5',
									reference : 'tk10Name',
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
									fieldLabel : 'Value'+ "<span class='required-cls'>*</span>",
									labelWidth : 90
								}, {
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
//									padding : '0 0 0 5',
									maxLength : 20,
									allowBlank : false,
									reference : 'tk1Val',
									name : 'tk1Val'
								}, {
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk2Val',
									name : 'tk2Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk3Val',
									name : 'tk3Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk4Val',
									name : 'tk4Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk5Val',
									name : 'tk5Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk6Val',
									name : 'tk6Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk7Val',
									name : 'tk7Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk8Val',
									name : 'tk8Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk9Val',
									name : 'tk9Val'
								},{
									columnWidth : .08,
									xtype : 'customtextfield',
									hideTrigger : true,
									padding : '0 0 0 5',
									maxLength : 20,
									reference : 'tk10Val',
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