{**
 * templates/frontend/pages/issue.tpl
 *
 * Copyright (c) 2014-2020 Simon Fraser University
 * Copyright (c) 2003-2020 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief Display a landing page for a single issue. It will show the table of contents
 *  (toc) or a cover image, with a click through to the toc.
 *
 * @uses $issue Issue The issue
 * @uses $issueIdentification string Label for this issue, consisting of one or
 *       more of the volume, number, year and title, depending on settings
 * @uses $issueGalleys array Galleys for the entire issue
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$issueIdentification}

<div class="container page-issue">

	{* Display a message if no current issue exists *}
	{if !$issue}
		<div class="page-header page-issue-header">
			{include file="frontend/components/notification.tpl" messageKey="current.noCurrentIssueDesc"}
		</div>

	{* Display an issue with the Table of Contents *}
	{else}
		{* Show the title above the description only if it's set to be shown and isn't already the main heading *}
		{assign var=issueDescriptionTitle value=''}
		{if $issue->getIssueSeries() && $issue->getShowTitle()}
			{assign var=issueDescriptionTitle value=$issue->getLocalizedTitle()}
		{/if}
		<div class="page-header page-issue-header">

		{* Indicate if this is only a preview *}
		{if !$issue->getPublished()}
			{include file="frontend/components/notification.tpl" messageKey="editor.issues.preview"}
		{/if}

			<h1>{if $issue->getIssueSeries()}{$issue->getIssueSeries()|escape}{else}{$issue->getIssueIdentification()|escape}{/if}</h1>
			{if $issue->getDatePublished()}
				<div class="page-issue-date">
					{translate key="plugins.themes.healthSciences.currentIssuePublished" date=$issue->getDatePublished()|date_format:$dateFormatLong}
				</div>
			{/if}

			{* DOI *}
			{assign var=doiObject value=$issue->getData('doiObject')}
			{if $doiObject}
				{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')|escape}
				<div class="page-issue-doi">
					<a href="{$doiUrl}">
						{$doiUrl}
					</a>
				</div>
			{/if}

			{* Pub IDs (other than DOI; requires plugins) *}
			{foreach from=$pubIdPlugins item=pubIdPlugin}
				{if $pubIdPlugin->getPubIdType() == 'doi'}
					{continue}
				{/if}
				{assign var=pubId value=$issue->getStoredPubId($pubIdPlugin->getPubIdType())}
				{if $pubId}
					{assign var="pubIdUrl" value=$pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
					{if $pubIdUrl}
						{capture assign="pubId"}
							<a href="{$pubIdUrl}">
								{$pubIdUrl}
							</a>
						{/capture}
					{/if}
					<div class="page-issue-doi">
						{translate key="plugins.themes.healthSciences.issuePubId" pubIdType=$pubIdPlugin->getPubIdDisplayType()|escape pubId=$pubId}
					</div>
				{/if}
			{/foreach}
		</div>

		<div class="row justify-content-center page-issue-details">
			{if $issueGalleys || $issue->hasDescription() || $issueDescriptionTitle}
				<div class="col-lg-9">
					<div class="page-issue-description-wrapper">
						{if $issue->hasDescription() || $issueDescriptionTitle}
							<div class="page-issue-description">
								<div class="h2">
									{if $issueDescriptionTitle}
										{$issueDescriptionTitle|escape}
									{else}
										{translate key="plugins.themes.healthSciences.issueDescription"}
									{/if}
								</div>
								{$issue->getLocalizedDescription()|strip_unsafe_html}
							</div>
						{/if}
						{if $issueGalleys}
							<div class="page-issue-galleys">
								<div class="h3">
									{translate key="issue.fullIssue"}
								</div>
								{foreach from=$issueGalleys item=galley}
									{include file="frontend/objects/galley_link.tpl" parent=$issue purchaseFee=$currentJournal->getSetting('purchaseIssueFee') purchaseCurrency=$currentJournal->getSetting('currency')}
								{/foreach}
							</div>
						{/if}
					</div>
				</div>
			{/if}
			{if $issue->getLocalizedCoverImageUrl()}
				<div class="col-lg-3">
					<a href="{url op="view" page="issue" path=$issue->getBestIssueId()}">
						<img class="img-fluid page-issue-cover" src="{$issue->getLocalizedCoverImageUrl()|escape}"{if $issue->getLocalizedCoverImageAltText() != ''} alt="{$issue->getLocalizedCoverImageAltText()|escape}"{/if}>
					</a>
				</div>
			{/if}
		</div><!-- .row -->

		<div class="row{if !$issue->getLocalizedDescription() || !$issue->getLocalizedCoverImageUrl()} issue-wrapper{/if}">
			<div class="col-12 col-lg-9">
				{include file="frontend/objects/issue_toc.tpl" sectionHeading="h2"}
			</div>
		</div>
	{/if}
</div>

{include file="frontend/components/footer.tpl"}
