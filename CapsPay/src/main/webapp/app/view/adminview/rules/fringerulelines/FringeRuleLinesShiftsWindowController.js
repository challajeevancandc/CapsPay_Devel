
Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindowController', {
    extend : 'Ext.app.ViewController',
    alias : 'controller.rules-fringerulelines-fringerulelinesshiftswindow-viewctrl',
   // requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindow'],
    FringeRuleLinesController : null,
    fringeLineId : null,
    effectiveDate : null,
    isShift : null,
    deletedRecords : [],

    onSaveShiftsBtnClick : function (btn) {
        var me = this;
        var shiftRecords = me.lookupReference('fringeRuleLinesShiftsGrid').getStore().data.items;
        me.FringeRuleLinesController.fringeLineDetailWelfareDaysList = [];
        for(var i=0;i<shiftRecords.length;i++){
            shiftRecords[i].data.fringeLineDetailId = Ext.ComponentQuery.query('#fringeRuleLinesGridItemId')[0].getSelection()[0].data.fringeLineDetailId;
            shiftRecords[i].data.isDeleted = 0;
            shiftRecords[i].data.updatedBy = Helper.getLoginUserId();
            shiftRecords[i].data.updatedDatetime = new Date();
            me.FringeRuleLinesController.fringeLineDetailWelfareDaysList.push(shiftRecords[i].data);
        }
        for(var i=0;i<me.deletedRecords.length;i++){
            me.FringeRuleLinesController.fringeLineDetailWelfareDaysList.push(me.deletedRecords[i].data);
        }
        me.FringeRuleLinesController.welfareDaysHeaderData = {};
        me.FringeRuleLinesController.welfareDaysHeaderData.fullShiftInHoursFrom = me.lookupReference('fullShiftDurationInHoursFrom').getValue();
        me.FringeRuleLinesController.welfareDaysHeaderData.fullShiftInHoursUpto = me.lookupReference('fullShiftDurationInHoursUpto').getValue();
        me.FringeRuleLinesController.welfareDaysHeaderData.partialShiftInHoursFrom = me.lookupReference('partialShiftDurationInHoursFrom').getValue();
        me.FringeRuleLinesController.welfareDaysHeaderData.partialShiftInHoursUpto = me.lookupReference('partialShiftDurationInHoursUpto').getValue();
    },
    onShiftsAfterRender : function (grid) {
        var me = this;
        var firngeGirdItem = Ext.ComponentQuery.query('#fringeRuleLinesGridItemId')[0].getSelection()[0].data;
        var welfareDaysStore = me.getStore('getFringeLineDetailWelfareDays');
        if (me.effectiveDate == null) {
            paramsObject = {
                'fringeLineId' : me.fringeLineId
            };
        } else {
            paramsObject = {
                'fringeLineId' : me.fringeLineId,
                'effectiveDate' : me.effectiveDate
            };
        }
        Helper.getStoreObject('fringeRuleLinesController/getFringeRuleLineDetails', 'CapsPay.model.rules.FringeRuleLineDetail', {
            'fringeLineId' : me.fringeLineId
        }, false).load(function(records, operation, success) {
            if (success) {
                if (records.length > 0) {
                    me.lookupReference('fullShiftDurationInHoursFrom').setValue(records[0].data.fullShiftInHoursFrom);
                    me.lookupReference('fullShiftDurationInHoursUpto').setValue(records[0].data.fullShiftInHoursUpto);
                    me.lookupReference('partialShiftDurationInHoursFrom').setValue(records[0].data.partialShiftInHoursFrom);
                    me.lookupReference('partialShiftDurationInHoursUpto').setValue(records[0].data.partialShiftInHoursUpto);
                }
            }
        });

        var gridStore = me.getStore('getFringeLineDetailWelfareDays');
        gridStore.getProxy().setExtraParam('fringeLineDetailId', firngeGirdItem.fringeLineDetailId);
        gridStore.load(function(records, operation, success) {
            if (success) {
                if (records.length != 0) {
                    me.lookupReference('fringeRuleLinesShiftsGrid').getStore().loadData(records);
                    me.lookupReference('lastUpdatedBy').setValue(records[0].data.updatedBy);
                    me.lookupReference('lastUpdatedDate').setValue(records[0].data.updatedOn);
                }else{
                    me.lookupReference('fringeRuleLinesShiftsGrid').getStore().add(Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays'));
                }
            } else {
                Ext.Msg.alert('Error', 'Error while fetching welfare days');
            }
        });
    },
    onAddRowBtnClick : function (btn) {
        var me = this;
        var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
        // grid length should not be more than 7  records.
        var record = Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays');
        /*,{
            fringeLineDetailWelfareDayId : 0,
            fringeLineDetailId : me.fringeLineDetailId,
            totalPartialShiftsInWeek : 0,
            totalFringe : 0,
            isDeleted : 0,
            createdBy : Helper.getLoginUserId(),
            createdDate : new Date(),
            updatedBy : Helper.getLoginUserId(),
            updatedDate : new Date(),
        }*/
        gridStore.add(record);
    },
    onDelRowBtnClick: function (btn, rowIndex) {
        var me = this;
        var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
        var record = gridStore.getAt(rowIndex);
        var delRec = Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays');
        Ext.apply(delRec.data, record.data);
        delRec.data.isDeleted = 1;
        me.deletedRecords.push(delRec);
        gridStore.remove(record);
    },
    onBeforeClose : function (win) {
        var me = this;
        me.deletedRecords = [];
    }

});
