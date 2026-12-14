{**
 * templates/frontend/objects/article_details.tpl
 *
 * Copyright (c) 2014-2026 Simon Fraser University
 * Copyright (c) 2003-2026 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief View of an Article which displays all details about the article.
 *  Expected to be primary object on the page.
 *
 * Core components are produced manually below. Additional components can added
 * via plugins using the hooks provided:
 *
 * Templates::Article::Main
 * Templates::Article::Details
 *
 * @uses $article Submission This article
 * @uses $publication Publication The publication being displayed
 * @uses $firstPublication Publication The first published version of this article
 * @uses $currentPublication Publication The most recently published version of this article
 * @uses $issue Issue The issue this article is assigned to
 * @uses $section Section The journal section this article is assigned to
 * @uses $categories Category The category this article is assigned to
 * @uses $primaryGalleys array List of article galleys that are not supplementary or dependent
 * @uses $supplementaryGalleys array List of article galleys that are supplementary
 * @uses $keywords array List of keywords assigned to this article
 * @uses $pubIdPlugins Array of pubId plugins which this article may be assigned
 * @uses $copyrightHolder array List of localized names of copyright holder
 * @uses $copyrightYear string Year of copyright
 * @uses $licenseTerms string License terms.
 * @uses $licenseUrl string URL to license. Only assigned if license should be
 *   included with published articles.
 * @uses $ccLicenseBadge string An image and text with details about the license
 *
 * @hook Templates::Article::Main []
 * @hook Templates::Article::Details []
 * @hook Templates::Article::Details::Reference []
 *}
<div class="article-details">
	<div class="page-header row">
		<div class="col-lg article-meta-mobile">
			{* Indicate if this is only a preview *}
			{if $publication->getData('status') !== PKP\publication\PKPPublication::STATUS_PUBLISHED}
				<div class="alert alert-primary" role="alert">
					{capture assign="submissionUrl"}{url page="dashboard" op="editorial" workflowSubmissionId=$article->getId()}{/capture}
					{translate key="submission.viewingPreview" url=$submissionUrl}
				</div>
			{* Notification that this is an old version *}
			{elseif $currentPublication->getId() !== $publication->getId()}
				<div class="alert alert-primary" role="alert">
					{capture assign="latestVersionUrl"}{url page="article" op="view" path=$article->getBestId()}{/capture}
					{translate key="submission.outdatedVersion"
						datePublished=$publication->getData('datePublished')|date_format:$dateFormatShort
						urlRecentVersion=$latestVersionUrl|escape
					}
				</div>
			{/if}

			{* Title and issue details *}
			{if $issue || $section}
				<div class="article-details-issue-section small-screen">
					{if $issue}
						<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}">{$issue->getIssueSeries()|escape}</a>{if $section}{translate key="common.commaListSeparator"}{/if}
					{/if}
					{if $section}
						<span>{$section->getLocalizedTitle()|escape}</span>
					{/if}
				</div>
			{/if}

			{if $issue}
				<div class="article-details-issue-identifier large-screen">
					<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}">{$issue->getIssueSeries()|escape}</a>
				</div>
			{/if}

			<h1 class="article-details-fulltitle">
				{$publication->getLocalizedFullTitle(null, 'html')|strip_unsafe_html}
			</h1>

			{if $section}
				<div class="article-details-issue-section large-screen">{$section->getLocalizedTitle()|escape}</div>
			{/if}

			{* DOI only for large screens *}
			{if $doiObject}
				{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')|escape}
				<div class="article-details-doi large-screen">
					<a href="{$doiUrl}">{$doiUrl}</a>
				</div>
			{/if}

			{* Date published & updated *}
			{if $publication->getData('datePublished')}
				<div class="article-details-published">
					{translate key="submissions.published"}
					{* If this is the original version *}
					{if $firstPublication->getID() === $publication->getId()}
						{$firstPublication->getData('datePublished')|date_format:$dateFormatShort}
					{* If this is an updated version *}
					{else}
						{translate key="submission.updatedOn" datePublished=$firstPublication->getData('datePublished')|date_format:$dateFormatShort dateUpdated=$publication->getData('datePublished')|date_format:$dateFormatShort}
					{/if}
				</div>
			{/if}

			{if $publication->getData('authors')}
				<ul class="authors-string">
					{foreach from=$publication->getData('authors') item=authorString key=authorStringKey}
						{strip}
							<li>
								{* Link to the author's details when there's something to show, including the contributor role *}
								{assign var=authorStringUserGroup value=$userGroupsById[$authorString->getData('userGroupId')]}
								{if count($authorString->getAffiliations()) > 0 or $authorString->getLocalizedBiography() or $authorString->getData('orcid') or $authorStringUserGroup->showTitle}
								<a class="author-string-href" href="#author-{$authorStringKey+1}">
									<span>{$authorString->getFullName()|escape}</span>
									<sup class="author-symbol author-plus">&plus;</sup>
									<sup class="author-symbol author-minus hidden">&minus;</sup>
								</a>
								{else}
									<span>{$authorString->getFullName()|escape}</span>
								{/if}
								{if $authorString->getData('orcid')}
									<a class="orcidImage" href="{$authorString->getData('orcid')|escape}">
										{if $authorString->hasVerifiedOrcid()}
											{$orcidIcon}
										{else}
											{$orcidUnauthenticatedIcon}
										{/if}
									</a>
								{/if}
							</li>
						{/strip}
					{/foreach}
				</ul>

				{* Authors *}
				{assign var="authorCount" value=$publication->getData('authors')|@count}
				{assign var="authorBioIndex" value=0}
				<div class="article-details-authors">
					{foreach from=$publication->getData('authors') item=author key=authorKey}
						<div class="article-details-author hideAuthor" id="author-{$authorKey+1}">
							<div class="article-details-author-name small-screen">
								{$author->getFullName()|escape}
							</div>
							{if count($author->getAffiliations()) > 0}
								{foreach name="affiliations" from=$author->getAffiliations() item="affiliation"}
									{if $affiliation->getLocalizedName() || $affiliation->getRor()}
										<div class="article-details-author-affiliation">
											{if $affiliation->getLocalizedName()}
												{$affiliation->getLocalizedName()|escape}
											{/if}
											{if $affiliation->getRor()}
												<a class="rorImage" href="{$affiliation->getRor()|escape}">{$rorIdIcon|trim}</a>
											{/if}
										</div>
									{/if}
								{/foreach}
							{/if}
							{if $author->getLocalizedContributorRoleNames()}
								<div class="article-details-author-contributor-roles">
									{foreach $author->getLocalizedContributorRoleNames() as $contributorRoleName}
										{strip}
										{$contributorRoleName|escape}
										{if !$contributorRoleName@last}{translate key="common.commaListSeparator"}{/if}
										{/strip}
									{/foreach}
								</div>
							{/if}
							{if $author->getData('creditRoles')->isNotEmpty()}
								<div class="article-details-author-credit-roles">
									{foreach $author->getData('creditRoles') as $credit}
										{strip}
										{$creditRoleTerms.roles[$credit.role]|escape}
										{if $creditRoleTerms.degrees[$credit.degree]}
											&nbsp;({$creditRoleTerms.degrees[$credit.degree]|escape})
										{/if}
										{if !$credit@last}{translate key="common.commaListSeparator"}{/if}
										{/strip}
									{/foreach}
								</div>
							{/if}
							{if $author->getData('orcid')}
								<div class="article-details-author-orcid">
									<a href="{$author->getData('orcid')|escape}" target="_blank">
										{if $author->hasVerifiedOrcid()}
											{$orcidIcon}
										{else}
											{$orcidUnauthenticatedIcon}
										{/if}
										{$author->getOrcidDisplayValue()|escape}
									</a>
								</div>
							{/if}
							{if $author->getLocalizedBiography()}
								<button type="button" class="article-details-bio-toggle" data-bs-toggle="modal" data-bs-target="#authorBiographyModal{$authorKey+1}">
									{translate key="plugins.themes.healthSciences.article.authorBio"}
								</button>
								{* Store author biographies to print as modals in the footer *}
								{capture append="authorBiographyModalsTemp"}
									<div
										class="modal fade"
										id="authorBiographyModal{$authorKey+1}"
										tabindex="-1"
										role="dialog"
										aria-labelledby="authorBiographyModalTitle{$authorKey+1}"
										aria-hidden="true"
									>
										<div class="modal-dialog" role="document">
											<div class="modal-content">
												<div class="modal-header">
													<div class="modal-title" id="authorBiographyModalTitle{$authorKey+1}">
														{$author->getFullName()|escape}
													</div>
													<button type="button" class="close" data-bs-dismiss="modal" aria-label="{translate|escape key="common.close"}">
														<span aria-hidden="true">&times;</span>
													</button>
												</div>
												<div class="modal-body">
													{$author->getLocalizedBiography()|strip_unsafe_html}
												</div>
											</div>
										</div>
									</div>
								{/capture}
							{/if}
						</div>
					{/foreach}
				</div>

			{/if}
		</div>
	</div><!-- .page-header -->

	<div class="row justify-content-md-center" id="mainArticleContent">
		<div class="col-lg-3 order-lg-2" id="articleDetailsWrapper">
			<div class="article-details-sidebar" id="articleDetails">

				{* Article/Issue cover image *}
				{if $publication->getLocalizedData('coverImage') || ($issue && $issue->getLocalizedCoverImage())}
					<div class="article-details-block article-details-cover">
						{if $publication->getLocalizedData('coverImage')}
							{assign var="coverImage" value=$publication->getLocalizedData('coverImage')}
							<img
								class="img-fluid"
								src="{$publication->getLocalizedCoverImageUrl($article->getData('contextId'))|escape}"
								alt="{$coverImage.altText|escape|default:''}"
							>
						{else}
							<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}">
								<img
									class="img-fluid"
									src="{$issue->getLocalizedCoverImageUrl()|escape}"
									alt="{$issue->getLocalizedCoverImageAltText()|escape|default:''}"
								>
							</a>
						{/if}
					</div>
				{/if}

				{* Pass author biographies to a global variable for use in footer.tpl *}
				{capture name="authorBiographyModals"}
					{foreach from=$authorBiographyModalsTemp item="modal"}
						{$modal}
					{/foreach}
				{/capture}

        		{* Display other versions *}
        		{if $publication->getData('datePublished')}
          			{if count($article->getPublishedPublications()) > 1}
						<div class="article-details-block">
							<h2 class="article-details-heading">
								{translate key="submission.versions"}
							</h2>
							<ul>
							{foreach from=array_reverse($article->getPublishedPublications()) item=iPublication}
								{capture assign="name"}{translate key="submission.versionIdentity" datePublished=$iPublication->getData('datePublished')|date_format:$dateFormatShort version=$iPublication->getData('versionString')}{/capture}
								<li>
									{if $iPublication->getId() === $publication->getId()}
										{$name}
									{elseif $iPublication->getId() === $currentPublication->getId()}
										<a href="{url page="article" op="view" path=$article->getBestId()}">{$name}</a>
									{else}
										<a href="{url page="article" op="view" path=$article->getBestId()|to_array:"version":$iPublication->getId()}">{$name}</a>
									{/if}
								</li>
							{/foreach}
							</ul>
						</div>
          			{/if}
				{/if}

				{* Article Galleys (sidebar -- only visible on small devices) *}
				{if $primaryGalleys || $jatsDownloadUrl}
					<div class="article-details-block article-details-galleys article-details-galleys-sidebar">
						{foreach from=$primaryGalleys item=galley}
							<div class="article-details-galley">
								{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication galley=$galley purchaseFee=$currentJournal->getData('purchaseArticleFee') purchaseCurrency=$currentJournal->getData('currency')}
							</div>
						{/foreach}
						{* JATS XML Link *}
						{if $jatsDownloadUrl}
							<div class="article-details-galley">
								<a class="btn btn-primary xml" href="{$jatsDownloadUrl|escape}">
									{translate key="publication.jats.download"}
								</a>
							</div>
						{/if}
					</div>
				{/if}

				{* Supplementary galleys *}
				{if $supplementaryGalleys}
					<div class="article-details-block article-details-galleys-supplementary">
						<h2 class="article-details-heading">{translate key="plugins.themes.healthSciences.article.supplementaryFiles"}</h2>
						{foreach from=$supplementaryGalleys item=galley}
							<div class="article-details-galley">
								{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication galley=$galley isSupplementary="1"}
							</div>
						{/foreach}
					</div>
				{/if}

				{* Keywords *}
				{if !empty($publication->getLocalizedData('keywords'))}
					<div class="article-details-block article-details-keywords">
						<h2 class="article-details-heading">
							{translate key="article.subject"}
						</h2>
						<div class="article-details-keywords-value">
							{foreach name=keywords from=$publication->getLocalizedData('keywords') item=keyword}
								<span>{$keyword.name|escape}</span>{if !$smarty.foreach.keywords.last}<br>{/if}
							{/foreach}
						</div>
					</div>
				{/if}

				{if $categories}
					<div class="article-details-block article-details-categories">
						<h2 class="article-details-heading">
							{translate key="category.category"}
						</h2>
						<ul class="article-details-categories-value">
							{foreach from=$categories item=category}
								<li><a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="category" path=$category->getPath()|escape}">{$category->getLocalizedTitle()|escape}</a></li>
							{/foreach}
						</ul>
					</div>
				{/if}

				{* Article number *}
				{if $publication->getData('articleNumber')}
					<div class="article-details-block article-details-article-number">
						<h2 class="article-details-heading">
							{translate key="submission.articleNumber"}
						</h2>
						<div class="article-details-article-number-value">
							{$publication->getData('articleNumber')|escape}
						</div>
					</div>
				{/if}

				{* Data Availability Statement *}
				{assign 'dataAvailability' $publication->getLocalizedData('dataAvailability')}
				{if $dataAvailability}
					<div class="article-details-block article-details-dataAvailability" id="data-availability-statement">
						<h2 class="article-details-heading">
							{translate key="submission.dataAvailability"}
						</h2>
						{$dataAvailability|strip_unsafe_html}
					</div>
				{/if}

				{* Funding Statement *}
				{if $publication->getLocalizedData('fundingStatement')}
					<div class="article-details-block article-details-funding-statement" id="funding-statement">
						<h2 class="article-details-heading">
							{translate key="submission.fundingStatement"}
						</h2>
						{$publication->getLocalizedData('fundingStatement')|strip_unsafe_html}
					</div>
				{/if}

				{* Funders *}
				{if $article->getData('funders')->isNotEmpty()}
					<div class="article-details-block article-details-funders" id="funding-data">
						<h2 class="article-details-heading">
							{translate key="submission.funders"}
						</h2>
						<ul class="article-details-funders-value">
							{foreach from=$article->getData('funders') item=funder}
								<li>
									<span class="funder">
										{$funder->getLocalizedData('name')|escape}
										{if $funder->ror}<a class="rorImage" href="{$funder->ror|escape}">{$rorIdIcon|trim}</a>{/if}
									</span>
									{if $funder->grants}
										<ul>
											{foreach from=$funder->grants item=grant}
												<li>
													{if $grant.grantName}<span>{$grant.grantName|escape}</span><br />{/if}
													{if $grant.grantNumber}<span>{translate key="submission.funders.funder.grant.number"} {$grant.grantNumber|escape}</span><br />{/if}
													{if $grant.grantDoi}<span>{translate key="submission.funders.funder.grant.doi"} <a href="https://doi.org/{$grant.grantDoi|escape}">https://doi.org/{$grant.grantDoi|escape}</a></span>{/if}
												</li>
											{/foreach}
										</ul>
									{/if}
								</li>
							{/foreach}
						</ul>
					</div>
				{/if}

				{* PubIds (other than DOI; requires plugins) *}
				{foreach from=$pubIdPlugins item=pubIdPlugin}
					{if $pubIdPlugin->getPubIdType() == 'doi'}
						{continue}
					{/if}
					{assign var=pubId value=$publication->getStoredPubId($pubIdPlugin->getPubIdType())}
					{if $pubId}
						<div class="article-details-block article-details-pubid">
							<h2 class="article-details-heading">
								{$pubIdPlugin->getPubIdDisplayType()|escape}
							</h2>
							<div class="article-details-pubid-value">
								{assign var="pubIdUrl" value=$pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
								{if $pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
									<a id="pub-id::{$pubIdPlugin->getPubIdType()|escape}" href="{$pubIdUrl}">
										{$pubIdUrl}
									</a>
								{else}
									{$pubId|escape}
								{/if}
							</div>
						</div>
					{/if}
				{/foreach}

				{call_hook name="Templates::Article::Details"}
			</div>
		</div>
		<div class="col-lg-9 order-lg-1" id="articleMainWrapper">
			<div class="article-details-main" id="articleMain">

				{* Abstract *}
				{if $publication->getLocalizedData('abstract')}
					<div class="article-details-block article-details-abstract">
						<h2 class="article-details-heading">{translate key="article.abstract"}</h2>
						{$publication->getLocalizedData('abstract')|strip_unsafe_html}
					</div>
				{/if}

				{* Plain language summary *}
				{if $publication->getLocalizedData('plainLanguageSummary')}
					<div class="article-details-block article-details-plain-language-summary">
						<h2 class="article-details-heading">{translate key="submission.plainLanguageSummary"}</h2>
						{$publication->getLocalizedData('plainLanguageSummary')|strip_unsafe_html}
					</div>
				{/if}

				{* DOI for small screens only *}
				{if $doiObject}
					{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')|escape}
					<div class="article-details-block article-details-doi small-screen">
						<a href="{$doiUrl}">{$doiUrl}</a>
					</div>
				{/if}

				{* Article Galleys (bottom) *}
				{if $primaryGalleys || $jatsDownloadUrl}
					<div class="article-details-block article-details-galleys article-details-galleys-btm">
						{foreach from=$primaryGalleys item=galley}
							<div class="article-details-galley">
								{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication galley=$galley purchaseFee=$currentJournal->getData('purchaseArticleFee') purchaseCurrency=$currentJournal->getData('currency')}
							</div>
						{/foreach}
						{* JATS XML Link *}
						{if $jatsDownloadUrl}
							<div class="article-details-galley">
								<a class="btn btn-primary xml" href="{$jatsDownloadUrl|escape}">
									{translate key="publication.jats.download"}
								</a>
							</div>
						{/if}
					</div>
				{/if}

				{* References *}
				{if count($parsedCitations) || (string) $publication->getData('citationsRaw')}
					<div class="article-details-block article-details-references">
						<h2 class="article-details-heading">
							{translate key="submission.citations"}
						</h2>
						<div class="article-details-references-value">
							{if count($parsedCitations)}
								{foreach from=$parsedCitations item=parsedCitation}
									<p>{$parsedCitation->getRawCitationWithLinks()|strip_unsafe_html} {call_hook name="Templates::Article::Details::Reference" citation=$parsedCitation}</p>
								{/foreach}
							{else}
								{$publication->getData('citationsRaw')|escape|nl2br}
							{/if}
						</div>
					</div>
				{/if}

				{* Public comments *}
				{if $enablePublicComments}
					<div class="article-details-block article-details-comments" id="public-comments" data-vue-root>
						<h2 class="article-details-heading">
							{translate key="manager.userComment.comments"}
						</h2>
						<pkp-comments v-bind='{$userCommentsInitConfig|json_encode}'></pkp-comments>
					</div>
				{/if}

				{* Licensing info *}
				{assign 'licenseTerms' $currentContext->getLocalizedData('licenseTerms')}
				{assign 'copyrightHolder' $publication->getLocalizedData('copyrightHolder')}
				{* overwriting deprecated variables *}
				{assign 'licenseUrl' $publication->getData('licenseUrl')}
				{assign 'copyrightYear' $publication->getData('copyrightYear')}

				{if $licenseTerms || $licenseUrl}
					<div class="article-details-block article-details-license">
						{if $licenseUrl}
							{if $ccLicenseBadge}
								{$ccLicenseBadge}
									{if $copyrightHolder}
										<p>{translate|escape key="submission.copyrightStatement" copyrightHolder=$copyrightHolder copyrightYear=$copyrightYear}</p>
									{/if}
							{else}
								<a href="{$licenseUrl|escape}" class="copyright">
									{if $copyrightHolder}
										{translate|escape key="submission.copyrightStatement" copyrightHolder=$copyrightHolder copyrightYear=$copyrightYear}
									{else}
										{translate key="submission.license"}
									{/if}
								</a>
							{/if}
						{/if}
						{$licenseTerms}
					</div>
				{/if}

				{call_hook name="Templates::Article::Main"}

				{* Usage statistics chart*}
				{if $activeTheme->getOption('displayStats') != 'none'}
					{$activeTheme->displayUsageStatsGraph($article->getId())}
					<section class="item downloads_chart">
						<h2 class="label">
							{translate key="plugins.themes.healthSciences.displayStats.downloads"}
						</h2>
						<div class="value">
							<canvas class="usageStatsGraph" data-object-type="Submission" data-object-id="{$article->getId()|escape}"></canvas>
							<div class="usageStatsUnavailable" data-object-type="Submission" data-object-id="{$article->getId()|escape}">
								{translate key="plugins.themes.healthSciences.displayStats.noStats"}
							</div>
						</div>
					</section>
				{/if}

			</div>
		</div>

		<div class="col-lg-12 order-lg-3 article-footer-hook">
			{call_hook name="Templates::Article::Footer::PageFooter"}
		</div>

	</div>
</div>
