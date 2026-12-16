pragma solidity ^0.8.26;

import {Proficoin} from "./token.sol";

contract PropertyContract {

 

struct Property  {
    address owner;
    bool encumbered;
    uint256 area;
    bool  propertyType;
    uint256 operatingYears;

}

Proficoin profiCoin;



struct Sale {
        uint256 propertyId;
        address seller;
        address buyer;
        uint256 price;
        uint256 dedlaine;
        bool active;
        uint256 startTime;
}

struct Gift {
    uint256 propertyId;
    address sender;
    address receiver;
    bool active;
}

struct Pledge {
    uint256 propertyId;
    address owner;
    address  lender;
    uint256 amount;
    uint256 duration;
    uint256 deadline;
    bool active;
    bool accepted;
}


mapping(uint => mapping(address => uint)) lockedTokens;

mapping(uint256 => Property ) public properties;
uint256 public propertyCount;

mapping(uint256 => Sale ) public sales;
uint256 public saleCount;

mapping(uint256 => Gift) public gifts;
uint256 public giftsCount;

mapping(uint256 => Pledge) public pledges;
uint256 public pledgeCount;


constructor(
        address _profiCoin
)
{
profiCoin = Proficoin(_profiCoin);
}

function createProperty(uint256 area, bool properyType, uint256  operatingYerars)  public {
 propertyCount++;

 properties[propertyCount] = Property({
    owner: msg.sender,
    encumbered: false,
    area: area,
    propertyType: properyType,
    operatingYears: operatingYerars
    });
}

function getProperty(uint256 id) public view returns (Property memory) {
    return properties[id];

}

function createSale (uint256 propertyId,  uint256 price, uint256 timeSale ) public {
require(properties[propertyId].owner == msg.sender, "Not owner");

saleCount++;

sales[saleCount] = Sale({
    propertyId: propertyId,
    seller: msg.sender,
    buyer: address(0),
    price: price,
    dedlaine: block.timestamp + timeSale,
    startTime: block.timestamp,
    active: true
});
}

function buyProptrty (uint256 salidId) public {
    Sale storage  sale = sales[salidId];

    require(sale.active,  'Sale is active');
    require(sale.buyer == address(0), 'Alredy');
    require(block.timestamp < sale.dedlaine, 'Time is over');

    profiCoin.transfer(msg.sender, address(this),  sale.price);

    sale.buyer = msg.sender;

}

function confirmSale (uint256 saleId) public{
    Sale storage sale =  sales[saleId];

    require(sale.active, 'Sale yes');
    require(msg.sender ==  sale.seller, unicode'альхаим дулеля ');
    require(sale.buyer == address(0), 'NO buyer');
    require(block.timestamp <=  sale.dedlaine, 'Sale expired');


    profiCoin.transfer(address(this), msg.sender, sale.price);

    Property storage property =  properties[sale.propertyId];

    property.owner = sale.buyer;


    property.operatingYears = property.operatingYears + (block.timestamp -  sale.startTime);
    sale.active = false;

}

function cancelSale (uint256 saleId) public {
 Sale storage sale =  sales[saleId];

require(sale.active, 'Sale inactive');
require(msg.sender == sale.seller, 'Not seler');

sale.active = false;

    if (sale.buyer !=  address(0)) {
        profiCoin.transfer(address(this), sale.buyer, sale.price);

    }

}

function requestRefund(uint256 saleId) public {
Sale storage sale = sales[saleId];

require(sale.active, "Sale inactive");
require(msg.sender == sale.buyer, "Not buyer");
require(block.timestamp > sale.dedlaine, "Sale not expired");

sale.active = false;

profiCoin.transfer(address(this), sale.buyer, sale.price);
}

function getSale(uint256 saleId) public view returns (Sale memory){
    return sales[saleId];
}

function createGift(uint256 propertyId, address receiver) public {

    require(properties[propertyId].owner == msg.sender, "Not owner");
    require(receiver != address(0), "Invalid receiver");

    giftsCount++;

    gifts[giftsCount] = Gift({
        propertyId: propertyId,
        sender: msg.sender,
        receiver: receiver,
        active: true
    });

}

function confirmGift(uint256 giftId) public {
    Gift storage gift = gifts[giftId];

    require(gift.active, 'Gift inactive');
    require(msg.sender == gift.receiver, 'Not receiver');

    Property storage property = properties[gift.propertyId];

    require(property.owner == gift.sender, 'Not owner');

    property.owner = gift.receiver;
    gift.active = false;

}

function cancelGift(uint256 giftId) public {
    Gift storage gift = gifts[giftId];

    require(gift.active, "Gift inactive");
    require(msg.sender == gift.sender, "Not sender");

    gift.active = false;
}

function getGift(uint256 giftId) public view returns (Gift memory) {
    return gifts[giftId];
}

function createPledge(uint256 propertyId,  uint256 amount, uint256 duration) public {

require(properties[propertyId].owner == msg.sender, "Not owner");
require(!properties[propertyId].encumbered, "Already pledged");
require(amount > 0, "Invalid amount");

pledgeCount++;

pledges[pledgeCount] = Pledge({
    propertyId: propertyId,
    owner: msg.sender,
    lender: address(0),
    amount: amount,
    duration: duration,
    deadline: 0,
    active: true,
    accepted: false
});

}

function takePledge(uint256 pledgeId) public {

    Pledge storage pledge = pledges[pledgeId];

    require(pledge.active, "Pledge inactive");
    require(!pledge.accepted, "Already accepted");
    require(msg.sender != pledge.owner, "Owner cannot lend");

    profiCoin.transfer(msg.sender, address(this), pledge.amount);

    pledge.lender = msg.sender;
    pledge.accepted = true;
}

function confirmPledge(uint256 pledgeId) public {
Pledge storage pledge = pledges[pledgeId];

require(pledge.active, "Pledge inactive");
require(pledge.accepted, "Not accepted");
require(msg.sender == pledge.owner, "Not owner");
require(pledge.deadline == 0, "Already confirmed");

Property storage property = properties[pledge.propertyId];

require(property.owner == msg.sender, "Not property owner");

pledge.deadline = block.timestamp + pledge.duration;
property.encumbered = true;
pledge.active = false;

profiCoin.transfer(address(this), pledge.owner, pledge.amount);
}

function cancelPledge (uint256 pledgeId) public {

    Pledge storage pledge = pledges[pledgeId];

    require(pledge.active, 'Pledge inktive');
    require(msg.sender == pledge.owner, "Not owner");
    require( pledge.deadline == 0, "Alredy  confirmer");

    pledge.active = false;

    if (pledge.accepted) {
        profiCoin.transfer(address(this), pledge.lender, pledge.amount);
    }

}

function withdrawPledge (uint256 pledgeId) public {

Pledge storage pledge = pledges[pledgeId];

require(pledge.active, 'Pledge inktive');
require(pledge.accepted, "Not accepted");
require(msg.sender == pledge.owner, "Not owner");
require( pledge.deadline == 0, "Alredy  confirmer");

pledge.active = false;

profiCoin.transfer(address(this), pledge.lender, pledge.amount);

}

function repayPledge  (uint256 pledgeId) public {

Pledge storage pledge = pledges[pledgeId];

require(pledge.active, 'Pledge inktive');
require(msg.sender == pledge.owner, "Not owner");
require( pledge.deadline == 0, "Alredy  confirmer");
require(block.timestamp <= pledge.deadline, "Time is  ovner");

Property storage property = properties[pledge.propertyId];

profiCoin.transfer(msg.sender, address(this), pledge.amount);
profiCoin.transfer(address(this), pledge.lender , pledge.amount);

property.owner  = pledge.lender;
property.encumbered = false;
}


function transferProperte  (uint256 pledgeId) public {

Pledge storage pledge = pledges[pledgeId];

require(pledge.active, 'Pledge inktive');
require( pledge.deadline != 0, "Not conifermed");
require(block.timestamp > pledge.deadline, "Time not  ovner");

Property storage property = properties[pledge.propertyId];

property.owner  = pledge.lender;
property.encumbered = false;

pledge.active = false;

}

function getPledge(uint256 pledgeId) public view returns (Pledge memory) {
    return pledges[pledgeId];
}
}