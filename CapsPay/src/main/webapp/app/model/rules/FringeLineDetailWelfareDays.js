/**
 * Fringe Rule Lines model
 *
 * @author svangara
 */

Ext.define('CapsPay.model.rules.FringeLineDetailWelfareDays', {
    extend : 'Ext.data.Model',
    idProperty : 'fringeLineId',
    fields : [{
        name : 'fringeLineDetailWelfareDayId',
        type : 'int'
    }, {
        name : 'fringeLineDetailId',
        type : 'int'
    }, {
        name : 'totalPartialShiftsInWeek',
        type : 'int'
    }, {
        name : 'totalFringe',
        type : 'int'
    }, {
        name : 'isDeleted',
        type : 'int'
    }, {
        name : 'createdBy',
        type : 'string'
    }, {
        name : 'createdDate',
        type : 'string'
    }, {
        name : 'updatedBy',
        type : 'int'
    }, {
        name : 'updatedDate',
        type : 'string'
    },{
        name : 'updateCount',
        type : 'int'
    }
    ]
});