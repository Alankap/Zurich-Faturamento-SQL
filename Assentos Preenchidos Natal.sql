SELECT *
FROM (
    SELECT
        me.id AS "ID da Matrícula (único)",
        pm_cohort.post_id AS "ID do Pedido",
        me.course_id,
        pm_cohort.meta_value AS "Metadados Cohort",
        ci.MDL_COHORT_ID AS "ID do cohort (controle)",
        ci.NAME AS "Nome do Grupo",
        pm_empresa.meta_value AS "Documento Cliente",
        ke.nome AS "Nome da Empresa",
        ke.email AS "Email da Empresa",
        me.user_id AS "ID do aluno (wp)",
        aluno.user_email AS "Email do Aluno",
        aluno.user_login AS "Login do Aluno",
        aluno.display_name AS "Nome do Aluno",
        me.product_id AS "ID do Produto",
        prod.order_item_name AS "Nome do Produto",
        pm_preco.meta_value AS "Valor Unitário R$",
        pm_desc.meta_value AS "Desconto Vinculado %",
        pm_pago.meta_value AS "Data do Pedido",
        ci.COHORT_MANAGER AS "ID do comprador (WP)",
        pm_customer.meta_value AS "Comprador (User ID WP)",
        preposto.user_email AS "Email do comprador",
        me.time AS "Data da Matrícula",
        ci.idnumber AS "IDnumber Moodle",
        ke.publica AS "ISENTA",
        ROW_NUMBER() OVER (PARTITION BY me.id ORDER BY prod.order_item_id) AS rn
    FROM wp_bp_cohort_info ci
    LEFT JOIN wp_moodle_enrollment me
        ON me.mdl_cohort_id = ci.MDL_COHORT_ID
    LEFT JOIN wp_users aluno
        ON aluno.ID = me.user_id
    LEFT JOIN wp_users preposto
        ON preposto.ID = ci.COHORT_MANAGER
    LEFT JOIN wp_postmeta pm_cohort
        ON pm_cohort.meta_key = 'eb_bp_mdl_cohort_id'
        AND pm_cohort.meta_value LIKE CONCAT('%i:', ci.MDL_COHORT_ID, ';%')
    LEFT JOIN wp_postmeta pm_customer
        ON pm_customer.post_id = pm_cohort.post_id
        AND pm_customer.meta_key = '_customer_user'
        AND pm_customer.meta_value = preposto.ID
    LEFT JOIN wp_postmeta pm_empresa
        ON pm_empresa.post_id = pm_cohort.post_id
        AND pm_empresa.meta_key = '_billing_company'
    LEFT JOIN wp_kapcr_empresa ke
        ON ke.cnpj = pm_empresa.meta_value
    LEFT JOIN wp_woocommerce_order_items prod
        ON prod.order_id = pm_cohort.post_id
    LEFT JOIN wp_woocommerce_order_itemmeta prod_meta
        ON prod_meta.order_item_id = prod.order_item_id
        AND prod_meta.meta_key = '_product_id'
        AND prod_meta.meta_value = me.product_id
    LEFT JOIN wp_postmeta pm_preco
        ON pm_preco.post_id = prod_meta.meta_value
        AND pm_preco.meta_key = '_price'
    LEFT JOIN wp_postmeta pm_desc
        ON pm_desc.post_id = pm_cohort.post_id
        AND pm_desc.meta_key = '_cart_discount'
    LEFT JOIN wp_postmeta pm_pago
        ON pm_pago.post_id = pm_cohort.post_id
        AND pm_pago.meta_key = '_paid_date'
    WHERE me.course_id NOT IN (11859, 11858)
) AS x
WHERE x.rn = 1;
