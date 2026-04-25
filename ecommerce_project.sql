-- =====================================================
-- PROJETO LÓGICO DE BANCO DE DADOS: E-COMMERCE
-- Desafio DIO - Modelagem e Queries SQL
-- =====================================================

drop database if exists ecommerce;
create database ecommerce;
use ecommerce;

-- =====================================================
-- CRIAÇÃO DAS TABELAS
-- =====================================================

-- -----------------------------------------------------
-- Tabela: clients
-- Refinamento: Cliente pode ser PJ ou PF, nunca ambos
-- -----------------------------------------------------
create table clients (
    idClient     int          auto_increment primary key,
    Fname        varchar(50)  not null,
    Minit        char(3),
    Lname        varchar(50)  not null,
    CPF          char(11)     unique,          -- apenas PF
    CNPJ         char(14)     unique,          -- apenas PJ
    Address      varchar(255),
    -- garante que é PF ou PJ, mas não os dois
    constraint chk_pf_or_pj check (
        (CPF is not null and CNPJ is null) or
        (CPF is null and CNPJ is not null)
    )
);

-- -----------------------------------------------------
-- Tabela: product
-- -----------------------------------------------------
create table product (
    idProduct          int           auto_increment primary key,
    Pname              varchar(255)  not null,
    classification_kids boolean      default false,
    category           enum('Eletrônico','Vestimenta','Brinquedos','Alimentos','Móveis') not null,
    avaliacao          float         default 0,
    size               varchar(10)
);

-- -----------------------------------------------------
-- Tabela: orders
-- Refinamento: Entrega com status e código de rastreio
-- -----------------------------------------------------
create table orders (
    idOrder          int           auto_increment primary key,
    idOrderClient    int           not null,
    orderStatus      enum('Cancelado','Confirmado','Em processamento') default 'Em processamento',
    orderDescription varchar(255),
    sendValue        float         default 10,
    paymentCash      boolean       default false,
    -- campos de entrega
    deliveryStatus   enum('Aguardando','Despachado','Em trânsito','Entregue','Devolvido') default 'Aguardando',
    trackingCode     varchar(50),
    constraint fk_orders_client foreign key (idOrderClient)
        references clients(idClient)
        on update cascade
        on delete restrict
);

-- -----------------------------------------------------
-- Tabela: productStorage
-- -----------------------------------------------------
create table productStorage (
    idProdStorage   int           auto_increment primary key,
    storageLocation varchar(255),
    quantity        int           default 0
);

-- -----------------------------------------------------
-- Tabela: payments
-- Refinamento: múltiplas formas de pagamento por cliente
-- -----------------------------------------------------
create table payments (
    idClient        int   not null,
    idPayment       int   not null,
    typePayment     enum('Boleto','Cartão','Pix','Dois cartões') not null,
    limitAvailable  float,
    primary key (idClient, idPayment),
    constraint fk_payments_client foreign key (idClient)
        references clients(idClient)
        on update cascade
        on delete cascade
);

-- -----------------------------------------------------
-- Tabela: supplier
-- -----------------------------------------------------
create table supplier (
    idSupplier  int           auto_increment primary key,
    SocialName  varchar(255)  not null,
    CNPJ        char(14)      not null,
    contact     char(11)      not null,
    constraint unique_supplier unique (CNPJ)
);

-- -----------------------------------------------------
-- Tabela: seller
-- -----------------------------------------------------
create table seller (
    idSeller    int           auto_increment primary key,
    SocialName  varchar(255)  not null,
    AbstName    varchar(255),
    CNPJ        char(14),
    CPF         char(11),
    location    varchar(255),
    contact     char(11)      not null,
    constraint unique_cnpj_seller unique (CNPJ),
    constraint unique_cpf_seller  unique (CPF)
);

-- -----------------------------------------------------
-- Tabela: productSeller (produto por vendedor)
-- -----------------------------------------------------
create table productSeller (
    idPseller    int  not null,
    idPproduct   int  not null,
    prodQuantity int  default 1,
    primary key (idPseller, idPproduct),
    constraint fk_productseller_seller  foreign key (idPseller)
        references seller(idSeller),
    constraint fk_productseller_product foreign key (idPproduct)
        references product(idProduct)
);

-- -----------------------------------------------------
-- Tabela: productOrder (produto por pedido)
-- -----------------------------------------------------
create table productOrder (
    idPOproduct  int  not null,
    idPOorder    int  not null,
    poQuantity   int  default 1,
    poStatus     enum('Disponível','Sem estoque') default 'Disponível',
    primary key (idPOproduct, idPOorder),
    constraint fk_productorder_product foreign key (idPOproduct)
        references product(idProduct),
    constraint fk_productorder_order   foreign key (idPOorder)
        references orders(idOrder)
);

-- -----------------------------------------------------
-- Tabela: storageLocation (produto no estoque)
-- -----------------------------------------------------
create table storageLocation (
    idLproduct  int           not null,
    idLstorage  int           not null,
    location    varchar(255)  not null,
    primary key (idLproduct, idLstorage),
    constraint fk_storagelocation_product foreign key (idLproduct)
        references product(idProduct),
    constraint fk_storagelocation_storage foreign key (idLstorage)
        references productStorage(idProdStorage)
);

-- -----------------------------------------------------
-- Tabela: productSupplier (produto por fornecedor)
-- -----------------------------------------------------
create table productSupplier (
    idPsSupplier  int  not null,
    idPsProduct   int  not null,
    quantity      int  not null,
    primary key (idPsSupplier, idPsProduct),
    constraint fk_productsupplier_supplier foreign key (idPsSupplier)
        references supplier(idSupplier),
    constraint fk_productsupplier_product  foreign key (idPsProduct)
        references product(idProduct)
);


-- =====================================================
-- INSERÇÃO DE DADOS (PERSISTÊNCIA PARA TESTES)
-- =====================================================

-- Clientes PF
insert into clients (Fname, Minit, Lname, CPF, Address) values
('Ana',    'C',  'Silva',     '12345678901', 'Rua das Flores, 10, São Paulo'),
('Bruno',  'R',  'Costa',     '23456789012', 'Av. Brasil, 200, Rio de Janeiro'),
('Carla',  'M',  'Pereira',   '34567890123', 'Rua XV, 55, Curitiba'),
('Diego',  'A',  'Souza',     '45678901234', 'Rua Boa Vista, 88, Belo Horizonte'),
('Eliane', 'T',  'Martins',   '56789012345', 'Alameda Santos, 300, São Paulo');

-- Clientes PJ
insert into clients (Fname, Lname, CNPJ, Address) values
('TechStore',  'LTDA',    '11222333000181', 'Av. Paulista, 1000, São Paulo'),
('MegaShop',   'S.A.',    '22333444000192', 'Rua Augusta, 500, São Paulo');

-- Produtos
insert into product (Pname, classification_kids, category, avaliacao, size) values
('Notebook Dell',      false, 'Eletrônico',  4.7, NULL),
('Camiseta Polo',      false, 'Vestimenta',  4.2, 'M'),
('Carrinho Hot Wheels',true,  'Brinquedos',  4.9, 'P'),
('Arroz 5kg',          false, 'Alimentos',   4.5, NULL),
('Sofá 3 Lugares',     false, 'Móveis',      4.3, 'G'),
('Smartphone Samsung', false, 'Eletrônico',  4.6, NULL),
('Boneca Barbie',      true,  'Brinquedos',  4.8, 'M'),
('Mesa de Escritório', false, 'Móveis',      4.1, 'G');

-- Estoque
insert into productStorage (storageLocation, quantity) values
('Galpão A - Prateleira 1', 150),
('Galpão A - Prateleira 2', 80),
('Galpão B - Prateleira 1', 200),
('Galpão B - Prateleira 2', 45);

-- Localização dos produtos no estoque
insert into storageLocation (idLproduct, idLstorage, location) values
(1, 1, 'A1-01'),
(2, 1, 'A1-02'),
(3, 2, 'A2-01'),
(4, 3, 'B1-01'),
(5, 4, 'B2-01'),
(6, 1, 'A1-03'),
(7, 2, 'A2-02'),
(8, 4, 'B2-02');

-- Fornecedores
insert into supplier (SocialName, CNPJ, contact) values
('Dell Computadores',    '33444555000103', '11987650001'),
('Hering Têxtil',        '44555666000114', '47987650002'),
('Mattel Brasil',        '55666777000125', '11987650003'),
('Arrozeira Gaúcha',     '66777888000136', '51987650004'),
('Tok&Stok Móveis',      '77888999000147', '11987650005');

-- Produtos por fornecedor
insert into productSupplier (idPsSupplier, idPsProduct, quantity) values
(1, 1, 50),   -- Dell fornece Notebook
(1, 6, 80),   -- Dell fornece Smartphone
(2, 2, 200),  -- Hering fornece Camiseta
(3, 3, 300),  -- Mattel fornece Carrinho
(3, 7, 250),  -- Mattel fornece Barbie
(4, 4, 500),  -- Arrozeira fornece Arroz
(5, 5, 30),   -- Tok&Stok fornece Sofá
(5, 8, 40);   -- Tok&Stok fornece Mesa

-- Vendedores
insert into seller (SocialName, AbstName, CNPJ, CPF, location, contact) values
('Eletrônicos Silva',  'E.Silva',  '88999000000158', NULL,         'São Paulo',    '11999990001'),
('Moda & Cia',         'M.Cia',    '99000111000169', NULL,         'Rio de Janeiro','21999990002'),
('João Vendas',        'J.Vendas', NULL,             '67890123456','Curitiba',     '41999990003'),
('Brinquedos Top',     'B.Top',    '11100200000170', NULL,         'São Paulo',    '11999990004'),
('Dell Computadores',  'Dell',     '33444555000103', NULL,         'São Paulo',    '11987650001'); -- mesmo CNPJ do fornecedor Dell

-- Produtos por vendedor
insert into productSeller (idPseller, idPproduct, prodQuantity) values
(1, 1, 10),  -- E.Silva vende Notebook
(1, 6, 15),  -- E.Silva vende Smartphone
(2, 2, 50),  -- M.Cia vende Camiseta
(3, 4, 100), -- J.Vendas vende Arroz
(4, 3, 40),  -- B.Top vende Carrinho
(4, 7, 35),  -- B.Top vende Barbie
(5, 1, 8);   -- Dell vende Notebook

-- Pedidos
insert into orders (idOrderClient, orderStatus, orderDescription, sendValue, paymentCash, deliveryStatus, trackingCode) values
(1, 'Confirmado',       'Pedido notebook',       15.00, false, 'Entregue',   'BR123456789'),
(1, 'Confirmado',       'Pedido smartphone',     15.00, true,  'Em trânsito','BR234567890'),
(2, 'Em processamento', 'Pedido roupas',          0.00, false, 'Despachado', 'BR345678901'),
(3, 'Confirmado',       'Pedido brinquedos',     10.00, false, 'Aguardando', NULL),
(4, 'Cancelado',        'Pedido cancelado',      10.00, false, 'Devolvido',  'BR456789012'),
(5, 'Confirmado',       'Pedido móveis',         50.00, true,  'Em trânsito','BR567890123'),
(6, 'Confirmado',       'Compra corporativa TI', 20.00, false, 'Despachado', 'BR678901234'),
(2, 'Confirmado',       'Segundo pedido Bruno',   0.00, true,  'Entregue',   'BR789012345');

-- Produtos nos pedidos
insert into productOrder (idPOproduct, idPOorder, poQuantity, poStatus) values
(1, 1, 1, 'Disponível'),
(6, 2, 2, 'Disponível'),
(2, 3, 3, 'Disponível'),
(3, 4, 2, 'Disponível'),
(7, 4, 1, 'Disponível'),
(5, 5, 1, 'Disponível'),
(5, 6, 2, 'Disponível'),
(8, 6, 1, 'Disponível'),
(1, 7, 3, 'Disponível'),
(4, 8, 5, 'Disponível');

-- Pagamentos (múltiplas formas por cliente)
insert into payments (idClient, idPayment, typePayment, limitAvailable) values
(1, 1, 'Cartão',  5000.00),
(1, 2, 'Pix',     NULL),
(2, 1, 'Boleto',  NULL),
(2, 2, 'Cartão',  3000.00),
(3, 1, 'Pix',     NULL),
(4, 1, 'Cartão',  8000.00),
(5, 1, 'Dois cartões', 10000.00),
(6, 1, 'Boleto',  NULL),
(6, 2, 'Cartão',  20000.00);


-- =====================================================
-- QUERIES SQL
-- =====================================================

-- -------------------------------------------------------
-- 1. Quantos pedidos foram feitos por cada cliente?
-- -------------------------------------------------------
select
    concat(c.Fname, ' ', c.Lname) as Cliente,
    case when c.CPF is not null then 'PF' else 'PJ' end as Tipo,
    count(o.idOrder) as Total_Pedidos
from clients c
left join orders o on c.idClient = o.idOrderClient
group by c.idClient, c.Fname, c.Lname, c.CPF
order by Total_Pedidos desc;

-- -------------------------------------------------------
-- 2. Algum vendedor também é fornecedor?
--    (cruza CNPJ de seller com supplier)
-- -------------------------------------------------------
select
    s.SocialName  as Vendedor,
    su.SocialName as Fornecedor,
    s.CNPJ
from seller s
inner join supplier su on s.CNPJ = su.CNPJ
where s.CNPJ is not null;

-- -------------------------------------------------------
-- 3. Relação de produtos, fornecedores e estoques
-- -------------------------------------------------------
select
    p.Pname                         as Produto,
    p.category                      as Categoria,
    su.SocialName                   as Fornecedor,
    ps.quantity                     as Qtd_Fornecida,
    st.storageLocation              as Estoque,
    st.quantity                     as Qtd_Estoque
from product p
inner join productSupplier ps  on p.idProduct     = ps.idPsProduct
inner join supplier su         on ps.idPsSupplier  = su.idSupplier
inner join storageLocation sl  on p.idProduct     = sl.idLproduct
inner join productStorage st   on sl.idLstorage   = st.idProdStorage
order by p.category, p.Pname;

-- -------------------------------------------------------
-- 4. Relação de nomes dos fornecedores e seus produtos
-- -------------------------------------------------------
select
    su.SocialName  as Fornecedor,
    su.contact     as Contato,
    p.Pname        as Produto,
    p.category     as Categoria,
    ps.quantity    as Quantidade_Fornecida
from supplier su
inner join productSupplier ps on su.idSupplier  = ps.idPsSupplier
inner join product p          on ps.idPsProduct = p.idProduct
order by su.SocialName, p.Pname;

-- -------------------------------------------------------
-- 5. Filtro: pedidos confirmados com frete acima da média
-- -------------------------------------------------------
select
    o.idOrder        as Pedido,
    concat(c.Fname, ' ', c.Lname) as Cliente,
    o.orderStatus    as Status,
    o.sendValue      as Frete,
    o.deliveryStatus as Status_Entrega,
    o.trackingCode   as Rastreio
from orders o
inner join clients c on o.idOrderClient = c.idClient
where o.orderStatus = 'Confirmado'
  and o.sendValue > (select avg(sendValue) from orders)
order by o.sendValue desc;

-- -------------------------------------------------------
-- 6. Atributos derivados: valor total estimado por pedido
-- -------------------------------------------------------
select
    o.idOrder   as Pedido,
    concat(c.Fname, ' ', c.Lname) as Cliente,
    o.sendValue as Frete,
    count(po.idPOproduct) as Qtd_Itens,
    sum(po.poQuantity)    as Total_Produtos,
    -- valor derivado: frete + estimativa por item
    round(o.sendValue + (sum(po.poQuantity) * 10), 2) as Valor_Estimado
from orders o
inner join clients c      on o.idOrderClient = c.idClient
inner join productOrder po on o.idOrder      = po.idPOorder
group by o.idOrder, c.Fname, c.Lname, o.sendValue
order by Valor_Estimado desc;

-- -------------------------------------------------------
-- 7. HAVING: clientes com mais de 1 forma de pagamento
-- -------------------------------------------------------
select
    concat(c.Fname, ' ', c.Lname) as Cliente,
    case when c.CPF is not null then 'PF' else 'PJ' end as Tipo,
    count(p.idPayment)             as Formas_Pagamento,
    group_concat(p.typePayment separator ', ') as Tipos
from clients c
inner join payments p on c.idClient = p.idClient
group by c.idClient, c.Fname, c.Lname, c.CPF
having count(p.idPayment) > 1
order by Formas_Pagamento desc;

-- -------------------------------------------------------
-- 8. HAVING: fornecedores que fornecem mais de 1 produto
-- -------------------------------------------------------
select
    su.SocialName   as Fornecedor,
    count(ps.idPsProduct) as Qtd_Produtos,
    sum(ps.quantity)      as Total_Unidades
from supplier su
inner join productSupplier ps on su.idSupplier = ps.idPsSupplier
group by su.idSupplier, su.SocialName
having count(ps.idPsProduct) > 1
order by Qtd_Produtos desc;

-- -------------------------------------------------------
-- 9. Produtos disponíveis em estoque com avaliação > 4.5
-- -------------------------------------------------------
select
    p.Pname      as Produto,
    p.category   as Categoria,
    p.avaliacao  as Avaliação,
    st.storageLocation as Local_Estoque,
    st.quantity  as Qtd_Disponível
from product p
inner join storageLocation sl on p.idProduct   = sl.idLproduct
inner join productStorage st  on sl.idLstorage = st.idProdStorage
where p.avaliacao > 4.5
  and st.quantity > 0
order by p.avaliacao desc;

-- -------------------------------------------------------
-- 10. Pedidos com status de entrega e rastreio (JOIN complexo)
-- -------------------------------------------------------
select
    o.idOrder         as Pedido,
    concat(c.Fname, ' ', c.Lname) as Cliente,
    group_concat(p.Pname separator ', ') as Produtos,
    o.orderStatus     as Status_Pedido,
    o.deliveryStatus  as Status_Entrega,
    coalesce(o.trackingCode, 'Sem rastreio') as Rastreio,
    case o.paymentCash
        when true  then 'Pago'
        when false then 'Pendente'
    end as Pagamento
from orders o
inner join clients c       on o.idOrderClient = c.idClient
inner join productOrder po on o.idOrder       = po.idPOorder
inner join product p       on po.idPOproduct  = p.idProduct
group by o.idOrder, c.Fname, c.Lname, o.orderStatus,
         o.deliveryStatus, o.trackingCode, o.paymentCash
order by o.idOrder;

-- -------------------------------------------------------
-- 11. Ranking de produtos mais pedidos
-- -------------------------------------------------------
select
    p.Pname    as Produto,
    p.category as Categoria,
    sum(po.poQuantity) as Total_Vendido,
    count(distinct po.idPOorder) as Em_Pedidos,
    p.avaliacao as Avaliação
from product p
inner join productOrder po on p.idProduct = po.idPOproduct
group by p.idProduct, p.Pname, p.category, p.avaliacao
order by Total_Vendido desc;

-- -------------------------------------------------------
-- 12. Clientes PF x PJ: resumo de pedidos e gasto total
-- -------------------------------------------------------
select
    case when c.CPF is not null then 'Pessoa Física' else 'Pessoa Jurídica' end as Tipo_Cliente,
    count(distinct c.idClient)  as Qtd_Clientes,
    count(o.idOrder)            as Total_Pedidos,
    round(sum(o.sendValue), 2)  as Total_Frete,
    round(avg(o.sendValue), 2)  as Frete_Medio
from clients c
left join orders o on c.idClient = o.idOrderClient
group by Tipo_Cliente
order by Total_Pedidos desc;