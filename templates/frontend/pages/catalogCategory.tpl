{**
 * templates/frontend/pages/catalogCategory.tpl
 *
 * Copyright (c) 2014-2019 Simon Fraser University
 * Copyright (c) 2003-2019 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief Display the page to view a category of the catalog.
 *
 * @uses $category Category Current category being viewed
 * @uses $results array List of published submissions in this category
 * @uses $parentCategory Category Parent category if one exists
 * @uses $subcategories array List of subcategories if they exist
 * @uses $orderBy string Order option
 * @uses $orderDir string When set, either 'asc' or 'desc'
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$category->getLocalizedTitle()|escape}

<div class="container page-catalog-category">

	<div class="page-header page-category-header">
		<h1>{$category->getLocalizedTitle()|escape}</h1>
		<div class="page-category-count">
			{translate key="catalog.browseTitles" numTitles=$results->total()}
		</div>
	</div>

	{* Image and description *}
	{assign var="image" value=$category->getImage()}
	{assign var="description" value=$category->getLocalizedDescription()|strip_unsafe_html}
	{if $description || $image}
		<div class="row justify-content-center page-category-details">
			{if $description}
				<div class="col-lg-9">
					<div class="page-category-description-wrapper">
						{$description|strip_unsafe_html}
					</div>
				</div>
			{/if}
			{if $image}
				<div class="col-lg-3">
					<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="fullSize" type="category" id=$category->getId()}">
						<img class="img-fluid page-category-cover" src="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="fullSize" type="category" id=$category->getId()}" alt="{$category->getLocalizedTitle()|escape}" />
					</a>
				</div>
			{/if}
		</div>
	{/if}

	<div class="row{if !$description || !$image} justify-content-center{/if}">
		<div class="col-12 col-lg-9">
			{if $subcategories|@count}
				<nav class="category-subcategories" role="navigation">
					<h2 class="category-title">
						{translate key="catalog.category.subcategories"}
					</h2>
					<ul class="category-subcategories-list">
						{foreach from=$subcategories item=subcategory}
							<li>
								<a href="{url op="category" path=$subcategory->getPath()}">
									{$subcategory->getLocalizedTitle()|escape}
								</a>
							</li>
						{/foreach}
					</ul>
				</nav>
			{/if}

			<h2 class="category-title">
				{translate key="catalog.category.heading"}
			</h2>

			{* No published titles in this category *}
			{if !$results->total()}
				<p>{translate key="catalog.category.noItems"}</p>
			{else}
				<div class="category-toc">
					{foreach from=$results item=result}
						{include file="frontend/objects/article_summary.tpl" article=$result.submission hideGalleys=true}
					{/foreach}
				</div>

				{* Pagination *}
				<div class="pagination">
					{page_info iterator=$results}
					{page_links anchor="results" iterator=$results name="category" query=$query searchContext=$searchContext authors=$authors dateFromMonth=$dateFromMonth dateFromDay=$dateFromDay dateFromYear=$dateFromYear dateToMonth=$dateToMonth dateToDay=$dateToDay dateToYear=$dateToYear orderBy=$orderBy orderDir=$orderDir}
				</div>
			{/if}
		</div>
	</div>

</div><!-- .container -->

{include file="frontend/components/footer.tpl"}
